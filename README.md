# GPT Dot Launcher

[简体中文](README.zh-CN.md)

`gpt-dot` provides two launch paths on macOS. The normal path opens the
official ChatGPT desktop app in the usual session. The Dot path starts a
profile-aware local adapter with a separate, initially empty state directory.
You supply the adapter that can launch an independent desktop instance. The
normal path can be used with your existing CC Switch workflow.

## Quick start

1. Install the [official ChatGPT desktop app](https://chatgpt.com/download/) as
   `/Applications/ChatGPT.app` for the normal path. Check the
   [current macOS requirements](https://help.openai.com/en/articles/9275200-downloading-the-chatgpt-macos-app).
2. From the repository root, check the command and open the normal app as
   needed.

   ```sh
   ./bin/gpt-dot --help
   ./bin/gpt-dot normal --foreground
   ```

3. Configure your own executable Dot adapter. Put it outside the checkout and
   choose a new state root with an existing parent. If the second line is
   omitted, the launcher uses
   `~/Library/Application Support/GPT Dot Launcher`.

   ```sh
   export GPT_DOT_ADAPTER="$HOME/bin/my-dot-adapter"
   export GPT_DOT_STATE_DIR="$HOME/Library/Application Support/GPT Dot Test"
   ./bin/gpt-dot status
   ./bin/gpt-dot start --foreground
   ```

   `status` checks the launcher configuration. The first start creates
   `profile` under the state root. Later starts use the same profile. Choose a
   new root to start fresh.

## Local adapter

The adapter is an executable at an absolute path. It receives two arguments,
the absolute profile directory and the requested launch mode (`background`
or `foreground`). The launcher starts it from that profile directory with
`HOME` and a macOS system `PATH`. Caller-specific app configuration variables
are excluded. The adapter owns how its target handles the profile, the launch
request, and repeated starts.

For a backend that documents support for `--user-data-dir`, this wrapper
forwards the profile. Replace the path with the absolute path to that
backend's executable, save the wrapper outside the checkout, and make it
executable with `chmod u+x`. This backend example leaves focus behavior to
the app. [Chromium's user data directory documentation](https://chromium.googlesource.com/chromium/src/%2B/HEAD/docs/user_data_dir.md)

```sh
#!/bin/sh
set -eu
exec "/path/to/your/profile-aware-executable" "--user-data-dir=$1"
```

An adapter for ChatGPT must use a mechanism you have verified for the signed
desktop app, including separate helper state wherever the backend requires it. OpenAI's published Dot setup describes signing
in and allowing local access through the desktop app. It gives no documented
same-user ChatGPT desktop profile selector. If an adapter ignores the profile
or activates the daily instance, the independent workflow requires a
different backend. `gpt-dot` requires an adapter for Dot start and reserves the
normal app path for an explicit `normal` command.
[OpenAI's Dot setup guide](https://help.openai.com/en/articles/20001530-getting-started-with-your-dot)

## Verify the ChatGPT backend

Use a spare environment isolated from both live instances for the first
check of a new adapter. The project tests real concurrent fixture processes,
their separate files and environments, and the normal settings surviving the
test. The project has yet to verify ChatGPT login or Dot connectivity through
a real adapter.

1. Set `GPT_DOT_STATE_DIR` to a new path. Start the normal app as you usually
   do, then run `gpt-dot start --foreground` in the test environment. Confirm
   the second window is an independent instance and opens signed out. If it
   focuses the normal window or shows its existing sign-in, stop the
   acceptance test before signing in.
2. Sign in through the second app's GUI. Check that each window shows the
   intended account and the normal session still uses its existing setup.
3. In the second app, open your Dot profile. Under **Computers**, choose
   **Allow access** and confirm. Keep the Mac online and ChatGPT open, then
   check availability in the same panel.
4. Quit the test Dot instance from its own app menu. Start it again with the
   same state root and verify that its sign-in and connection return while the
   normal app remains available. To disconnect the test computer, use
   **Revoke access** in the Dot profile.

## Command reference

| Command | Behavior |
| --- | --- |
| `gpt-dot` or `gpt-dot start` | Request a background Dot launch using the configured adapter. |
| `gpt-dot start --foreground` | Request a foreground Dot launch for setup. |
| `gpt-dot normal [--foreground]` | Open the normal ChatGPT app using its regular environment. |
| `gpt-dot status` | Check adapter and local profile readiness. View actual connectivity under **Computers**. |
| `gpt-dot --help` | Show command help and examples. `help` and `-h` also work. |

To use `gpt-dot` by name in the current shell, run `export PATH="$PWD/bin:$PATH"`
from the repository root and confirm `command -v gpt-dot` points into the
checkout. This changes command resolution for the current shell. Read the
[manual](man/gpt-dot.1) with `man ./man/gpt-dot.1`.

Legacy `stop` and `restart` give GUI instructions. Quit the intended Dot
instance from its own menu, then use `gpt-dot start` to open it again.

## Built-in ChatGPT adapter preview

The local preview includes `bin/gpt-dot-chatgpt-adapter`. Its executable
verification can run without opening ChatGPT.

```sh
./bin/gpt-dot-chatgpt-adapter --check
/usr/bin/python3 -I -B tests/chatgpt_adapter.py -v
```

With an isolation-tested macOS installation, configure
`GPT_DOT_ADAPTER="$PWD/bin/gpt-dot-chatgpt-adapter"` and choose a new
`GPT_DOT_STATE_DIR` with an existing parent. The adapter uses separate desktop,
cache and helper directories. The preview accepts only the reviewed signed
build. The `normal` command keeps the standard launcher behavior. To roll
back, invoke the previous launcher or set `GPT_DOT_ADAPTER` to your previous
adapter and use its previous state directory. Keep both sets of state intact.

The acceptance test still requires a desktop environment isolated from daily
sessions. Use the official bundled Codex helper's device-code login with
`CODEX_HOME` set to the preview's private `profile/helper` directory.
The account or workspace must allow device-code login. This flow lets the
user choose the intended account in the browser. Keep the desktop's ordinary
sign-in links out of this test, since macOS can route a link to the default
app instance. [Codex authentication](https://developers.openai.com/codex/auth)

Once the separate desktop opens signed out and the adapter has created the
private file-store configuration, run the device flow from the same shell:

```sh
/usr/bin/env -i HOME="$HOME" PATH=/usr/bin:/bin:/usr/sbin:/sbin \
  CODEX_HOME="$GPT_DOT_STATE_DIR/profile/helper" \
  "/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex" \
  login --device-auth
```

The background mode detaches the launcher from the terminal. macOS and the
desktop app control window focus. Foreground mode keeps the terminal attached
until the separate desktop exits. When a signed app update changes the build,
the preview will stop at preflight and preserve the profile for revalidation.

In the isolated test arrangement, verify the separate desktop instance uses
the new profile before signing in, confirm the helper writes only to its
private home, enable **Computers** in the Dot profile, and verify access
again after quitting and reopening just the test instance. The live
desktop login and Dot continuity checks are pending.

## Development

Run `./tests/cli.sh` and `./tests/instances.sh` from the repository root. Both
use fresh synthetic state. The second test checks two processes running at
the same time. The GitHub Actions workflow runs both on macOS. See
[Contributing](CONTRIBUTING.md) for commit and review guidelines.

## License

The code and documentation in this repository are licensed under [MIT](LICENSE).
Third-party applications are distributed separately under their own terms.
