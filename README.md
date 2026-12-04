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

For a backend with its own profile and launch-mode options, a local wrapper
might forward the arguments this way. Replace the executable and options
with the interface your backend actually provides.

```sh
#!/bin/sh
set -eu
exec "/path/to/your/profile-aware-launcher" --profile "$1" --mode "$2"
```

The example options belong to the placeholder backend. An adapter for ChatGPT
must be able to start the signed app in an independent profile through a
mechanism you have verified. OpenAI's published Dot setup describes signing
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

## Development

Run `./tests/cli.sh` and `./tests/instances.sh` from the repository root. Both
use fresh synthetic state. The second test checks two processes running at
the same time. The GitHub Actions workflow runs both on macOS. See
[Contributing](CONTRIBUTING.md) for commit and review guidelines.
