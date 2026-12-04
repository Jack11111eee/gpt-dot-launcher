# GPT Dot Launcher

[English](README.md)

本项目记录在 macOS 上让官方 ChatGPT 桌面端供 Dot 使用，同时保留日常工作流程的
方法。当前本地草稿已包含设置指南。完善 `gpt-dot` 命令需要先审阅独立的启动器源码，
或获得按官方方式重新实现的授权。

## 设置 Dot 本地访问

1. 安装 [官方 ChatGPT 桌面端](https://chatgpt.com/download/)，通过图形界面登录。
   安装前可查看 [最新 macOS 系统要求](https://help.openai.com/en/articles/9275200-downloading-the-chatgpt-macos-app)。
2. 在桌面端打开 Dot 个人资料。在 **Computers**（电脑）下，为这台电脑选择
   **Allow access**（允许访问）并确认。
3. 保持 Mac 在线和 ChatGPT 处于打开状态。在 Dot 个人资料中确认电脑可用。
   如需取消访问，在同一页面选择 **Revoke access**（撤销访问）。
4. 日常使用可继续沿用原有的 CC Switch 设置和登录方式。Dot 的连接在 ChatGPT
   桌面端内设置。

[OpenAI 的 Dot 设置和故障排查指南](https://help.openai.com/en/articles/20001530-getting-started-with-your-dot)

## 账号和会话行为

OpenAI 文档介绍了在桌面端设置 Dot，以及在网页端和移动端切换账号的方式。
目前这些文档没有提供在同一个 macOS 用户下运行两个独立登录的桌面实例的方式。
重复启动桌面端无法保证获得独立的配置或会话，也无法保证 Dot 持续在线。
[Dot 设置](https://help.openai.com/en/articles/20001530-getting-started-with-your-dot) ·
[ChatGPT 账号切换](https://help.openai.com/en/articles/20001068-using-multiple-chatgpt-accounts-on-web-and-mobile)

如需使用另一个日常账号，可以让已登录的桌面端供 Dot 使用，日常账号在浏览器中
登录。如果两个工作流程都需要桌面端，macOS 提供独立用户账号和快速用户切换。
请在对应的 macOS 用户会话中通过官方桌面端登录，切换用户后先确认 Dot 仍能访问
这台电脑，再依赖这种用法。这个行为在本项目中尚未验证。
[Apple 的快速用户切换指南](https://support.apple.com/guide/mac-help/switch-quickly-between-users-mchlp2439/mac)

## 参与贡献

提交和测试规范见 [Contributing](CONTRIBUTING.md)。
