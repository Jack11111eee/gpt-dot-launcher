# GPT Dot Launcher

[简体中文](README.zh-CN.md)

`gpt-dot` opens the official ChatGPT desktop app in the current macOS user
session. Use ChatGPT's own interface to sign in and allow Dot to use the Mac.
If your daily work uses CC Switch, manage that setup as usual. The launcher
only sends a normal macOS open request to ChatGPT.

## Quick start

1. Install the [official ChatGPT desktop app](https://chatgpt.com/download/) as
   `/Applications/ChatGPT.app`. Check the
   [current macOS requirements](https://help.openai.com/en/articles/9275200-downloading-the-chatgpt-macos-app).
2. From the repository root, view the help and open ChatGPT from your macOS
   desktop session.

   ```sh
   ./bin/gpt-dot --help
   ./bin/gpt-dot start --foreground
   ```

3. Sign in through the desktop app. In your Dot profile, find **Computers**,
   choose **Allow access** for this Mac, and confirm.
4. Keep the Mac online and ChatGPT open. Check this Mac's availability under
   **Computers**. To disconnect it, use **Revoke access** in the same profile.
   [OpenAI's Dot setup and troubleshooting guide](https://help.openai.com/en/articles/20001530-getting-started-with-your-dot)

## Command reference

To use the command name `gpt-dot` in this terminal, run the following from the
repository root. The checkout's copy takes precedence for this terminal, and
the existing launcher stays on disk.

```sh
export PATH="$PWD/bin:$PATH"
command -v gpt-dot
```

| Command | Behavior |
| --- | --- |
| `gpt-dot` or `gpt-dot start` | Opens ChatGPT and asks macOS to leave it in the background. |
| `gpt-dot start --foreground` | Brings ChatGPT forward for sign-in or setup. |
| `gpt-dot --help` | Shows command help and examples. `help` and `-h` also work. |

Read the [manual page source](man/gpt-dot.1) or render it from the repository
root with `man ./man/gpt-dot.1`. Exit status `0` means help was shown or macOS
accepted the launch request. Check Dot's profile for actual connectivity.

## Migrating from the original launcher

The original separate-instance workflow depended on local app setup outside
the ordinary macOS launch flow. This version uses the normal macOS
Launch Services path. OpenAI documents Dot setup on desktop and account
switching on web and mobile. It gives no documented way to run two independent
signed-in copies of ChatGPT under the same macOS user. [Apple Launch Services](https://developer.apple.com/documentation/coreservices/launch_services) ·
[ChatGPT account switching](https://help.openai.com/en/articles/20001068-using-multiple-chatgpt-accounts-on-web-and-mobile)

| Legacy command | Use instead |
| --- | --- |
| `gpt-dot status` | Check **Computers** in your Dot profile. |
| `gpt-dot stop` | Choose **ChatGPT > Quit ChatGPT** in the app you want to close. |
| `gpt-dot restart` | Quit the app from its menu, then run `gpt-dot start`. |

These legacy commands print the corresponding instructions and return `69`.

If you need a different account for daily use, the ChatGPT web account can
serve that workflow while the signed-in desktop app is available to Dot. If
both workflows need a desktop app, macOS offers separate user accounts and
Fast User Switching. Sign in through the official app in the relevant macOS
session. Dot connectivity after switching users is unverified, so check
**Computers** in the Dot profile before relying on it.
[Apple's Fast User Switching guide](https://support.apple.com/guide/mac-help/switch-quickly-between-users-mchlp2439/mac)

## Development

Run `./tests/cli.sh` to exercise the command through an isolated `PATH` with a
mocked macOS launch command. The GitHub Actions workflow uses the same checks on macOS.
See [Contributing](CONTRIBUTING.md) for commit and review guidelines.
