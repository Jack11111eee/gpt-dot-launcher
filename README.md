# GPT Dot Launcher

[简体中文](README.zh-CN.md)

This project documents a macOS workflow for keeping the official ChatGPT
desktop app available for Dot while retaining a separate day-to-day workflow.
This local draft contains the setup guide. The `gpt-dot` command is pending
review of a standalone launcher source or approval for a fresh implementation.

## Set up Dot local access

1. Install the [official ChatGPT desktop app](https://chatgpt.com/download/)
   and sign in through its GUI. Check the
   [current macOS requirements](https://help.openai.com/en/articles/9275200-downloading-the-chatgpt-macos-app).
2. Open your Dot profile in the desktop app. Under **Computers**, select
   **Allow access** for this computer and confirm the request.
3. Keep the Mac online and ChatGPT open. Check the computer's availability in
   the Dot profile. If access needs to be removed, use **Revoke access** in the
   same profile.
4. Keep using your existing CC Switch setup and sign-in for your day-to-day
   workflow. The Dot setup is done inside ChatGPT.

[OpenAI's Dot setup and troubleshooting guide](https://help.openai.com/en/articles/20001530-getting-started-with-your-dot)

## Account and session behavior

OpenAI documents desktop setup for Dot and an account switcher for web and
mobile. That documentation gives no same-macOS-user route to two independent
signed-in desktop instances. Launching the desktop app twice gives no
guarantee of a separate profile, session, or persistent Dot connection.
[Dot setup](https://help.openai.com/en/articles/20001530-getting-started-with-your-dot) ·
[ChatGPT account switching](https://help.openai.com/en/articles/20001068-using-multiple-chatgpt-accounts-on-web-and-mobile)

If a different daily account is needed, the signed-in desktop app can serve Dot
while the daily account runs in a browser. For two desktop workflows, macOS
also offers separate user accounts and Fast User Switching. Sign in through
the official app in the relevant macOS user session and verify Dot's
availability after switching users before relying on that arrangement. This
project has yet to verify that behavior.
[Apple's Fast User Switching guide](https://support.apple.com/guide/mac-help/switch-quickly-between-users-mchlp2439/mac)

## Contribute

See [Contributing](CONTRIBUTING.md) for commit and test guidelines.
