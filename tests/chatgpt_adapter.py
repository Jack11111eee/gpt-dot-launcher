#!/usr/bin/python3
"""Exercise the candidate backend using private fixture directories and stub executables."""

import contextlib
import io
import os
from pathlib import Path
import subprocess
import tempfile
import time
import unittest
from unittest import mock

BASE = Path(__file__).resolve().parents[1]
SOURCE = BASE / "bin" / "gpt-dot-chatgpt-adapter"
BACKEND = {"__name__": "adapter_under_test"}
exec(compile(SOURCE.read_bytes(), str(SOURCE), "exec"), BACKEND)


class IsolatedAdapterTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name).resolve()
        self.profile = self.root / "profile with spaces"
        self.profile.mkdir(mode=0o700)
        self.normal = self.root / "normal state"
        self.normal.write_text("original normal settings\n")
        self.fixture = self.root / "desktop executable"
        self.fixture.write_text(
            """#!/bin/sh
set -eu
[ "$#" -eq 2 ]
[ "$1" = "--user-data-dir=$PWD/desktop" ]
[ "$2" = "--disk-cache-dir=$PWD/cache" ]
[ "$CODEX_HOME" = "$PWD/helper" ]
[ "$CODEX_ELECTRON_USER_DATA_PATH" = "$PWD/desktop" ]
[ "${NORMAL_SETTINGS+x}" = '' ]
[ "$(/bin/cat "$CODEX_HOME/config.toml")" = 'cli_auth_credentials_store = "file"' ]
printf '%s\\n' "$$" >> "$PWD/started"
i=0
while [ ! -f "$PWD/release" ] && [ "$i" -lt 90 ]; do
    /bin/sleep 0.1
    i=$((i + 1))
done
[ -f "$PWD/release" ]
"""
        )
        self.fixture.chmod(0o700)
        self.addCleanup(self.release)

    def release(self):
        if self.profile.is_dir() and not self.profile.is_symlink():
            (self.profile / "release").touch()
            self.wait_for(
                lambda: not (self.profile / BACKEND["PID_RECORD"]).exists(), timeout=3
            )

    def wait_for(self, predicate, timeout=4):
        deadline = time.monotonic() + timeout
        while time.monotonic() < deadline:
            if predicate():
                return
            time.sleep(0.03)
        self.assertTrue(predicate())

    def launch(self, program=None, profile=None):
        with contextlib.redirect_stdout(io.StringIO()):
            return BACKEND["launch"](program or self.fixture, profile or self.profile, "background")

    def test_launch_repeated_start_and_preserve_normal_settings(self):
        with mock.patch.dict(os.environ, {"NORMAL_SETTINGS": str(self.normal)}):
            self.assertEqual(self.launch(), 0)
            self.assertEqual(self.launch(), 0)
        started = (self.profile / "started").read_text().splitlines()
        self.assertEqual(len(started), 1)
        self.assertEqual(self.normal.read_text(), "original normal settings\n")
        for directory in ("desktop", "cache", "helper"):
            self.assertEqual((self.profile / directory).stat().st_mode & 0o777, 0o700)
        self.release()
        (self.profile / "release").unlink()
        self.assertEqual(self.launch(), 0)
        self.assertEqual(len((self.profile / "started").read_text().splitlines()), 2)

    def test_reject_unmanaged_state_without_creating_files(self):
        prior = self.profile / "existing"
        prior.write_text("existing settings")
        with self.assertRaisesRegex(BACKEND["AdapterError"], "belongs to another"):
            self.launch()
        self.assertEqual(list(self.profile.iterdir()), [prior])
        self.assertEqual(prior.read_text(), "existing settings")

    def test_reject_symlink_and_non_private_permissions(self):
        alias = self.root / "profile alias"
        alias.symlink_to(self.profile)
        with self.assertRaisesRegex(BACKEND["AdapterError"], "without symbolic links"):
            self.launch(profile=alias)
        self.profile.chmod(0o755)
        with self.assertRaisesRegex(BACKEND["AdapterError"], "private"):
            self.launch()

    def test_start_failure_releases_profile_lock_for_retry(self):
        bad = self.root / "exit-independently"
        bad.write_text("#!/bin/sh\nexit 13\n")
        bad.chmod(0o700)
        with self.assertRaisesRegex(BACKEND["AdapterError"], "exited or failed"):
            self.launch(program=bad)
        self.wait_for(lambda: not (self.profile / BACKEND["PID_RECORD"]).exists())
        self.assertEqual(self.launch(), 0)

    def test_reject_helper_override_without_overwriting_it(self):
        BACKEND["prepare_profile"](self.profile)
        config = self.profile / "helper" / "config.toml"
        config.write_text('cli_auth_credentials_store = "keyring"\n')
        with self.assertRaisesRegex(BACKEND["AdapterError"], "configuration changed"):
            self.launch()
        self.assertEqual(config.read_text(), 'cli_auth_credentials_store = "keyring"\n')
        self.assertFalse((self.profile / "started").exists())

    def test_real_cli_routes_to_candidate_without_inheriting_normal_settings(self):
        state = self.root / "managed state"
        self.profile = state / "profile"
        shim = self.root / "test adapter"
        shim.write_text(
            "#!/usr/bin/python3\n"
            "from pathlib import Path\n"
            "import sys\n"
            f"source = Path({str(SOURCE)!r})\n"
            "implementation = {'__name__': 'stubbed_signature_only'}\n"
            "exec(compile(source.read_bytes(), str(source), 'exec'), implementation)\n"
            f"implementation['signed_executable'] = lambda: Path({str(self.fixture)!r})\n"
            "sys.exit(implementation['main'](sys.argv[1:]))\n"
        )
        shim.chmod(0o700)
        environment = {
            "HOME": str(self.root),
            "PATH": "/usr/bin:/bin:/usr/sbin:/sbin",
            "NORMAL_SETTINGS": str(self.normal),
            "GPT_DOT_STATE_DIR": str(state),
            "GPT_DOT_ADAPTER": str(shim),
        }
        entry = BASE / "bin" / "gpt-dot"
        for arguments in ([], ["start"]):
            launch = subprocess.run(
                [str(entry), *arguments], env=environment, check=False,
                capture_output=True, text=True, timeout=12,
            )
            self.assertEqual(launch.returncode, 0, launch.stderr)
        self.assertEqual(len((self.profile / "started").read_text().splitlines()), 1)
        self.assertEqual(self.normal.read_text(), "original normal settings\n")

    def test_app_signature_failure_prevents_profile_initialization(self):
        result = subprocess.CompletedProcess(["codesign"], 1)
        bundle = self.root / "fixture.app"
        bundle.mkdir()
        self.assertFalse((self.profile / "helper").exists())
        with mock.patch.object(BACKEND["subprocess"], "run", return_value=result):
            with self.assertRaisesRegex(BACKEND["AdapterError"], "signature"):
                BACKEND["signed_executable"](bundle)
        self.assertFalse((self.profile / "helper").exists())


if __name__ == "__main__":
    unittest.main()
