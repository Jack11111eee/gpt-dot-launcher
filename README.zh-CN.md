# GPT Dot Launcher

[English](README.md)

`gpt-dot` 在当前 macOS 用户会话中打开官方 ChatGPT 桌面端。请在 ChatGPT
界面中登录，并允许 Dot 访问这台 Mac。日常工作如使用 CC Switch，可继续按现有
方式管理。启动器只向 macOS 发出正常的 ChatGPT 打开请求。

## 快速开始

1. 安装 [官方 ChatGPT 桌面端](https://chatgpt.com/download/)，放到
   `/Applications/ChatGPT.app`。安装前可查看
   [最新 macOS 系统要求](https://help.openai.com/en/articles/9275200-downloading-the-chatgpt-macos-app)。
2. 在 Mac 桌面会话的终端中进入仓库根目录，查看帮助并打开 ChatGPT。

   ```sh
   ./bin/gpt-dot --help
   ./bin/gpt-dot start --foreground
   ```

3. 在桌面端登录。打开 Dot 个人资料，在 **Computers**（电脑）下为这台 Mac
   选择 **Allow access**（允许访问），并确认。
4. 保持 Mac 在线和 ChatGPT 打开，在 **Computers** 下确认这台 Mac 可用。
   如需断开连接，在同一页面选择 **Revoke access**（撤销访问）。
   [OpenAI 的 Dot 设置和故障排查指南](https://help.openai.com/en/articles/20001530-getting-started-with-your-dot)

## 命令参考

如需在当前终端直接使用 `gpt-dot`，请在仓库根目录执行以下命令。当前终端会
优先使用仓库里的版本，原有启动器仍保留在磁盘上。

```sh
export PATH="$PWD/bin:$PATH"
command -v gpt-dot
```

| 命令 | 行为 |
| --- | --- |
| `gpt-dot` 或 `gpt-dot start` | 打开 ChatGPT，并请求 macOS 将其留在后台。 |
| `gpt-dot start --foreground` | 将 ChatGPT 切到前台，便于登录或设置。 |
| `gpt-dot --help` | 显示帮助和示例。也可用 `help` 或 `-h`。 |

可阅读[手册页源码](man/gpt-dot.1)，或在仓库根目录运行 `man ./man/gpt-dot.1`。
退出状态为 `0` 表示帮助已显示，或 macOS 已接受启动请求。实际连接状态请以
Dot 个人资料显示的结果为准。

## 从原启动器迁移

原来的双开需要在 macOS 常规启动流程之外单独设置应用。这个版本使用 macOS 的
Launch Services 正常打开 ChatGPT。OpenAI 文档介绍了桌面端的 Dot 设置，以及
网页端和移动端的账号切换。目前这些文档没有提供在同一个 macOS 用户下运行两个
独立登录的 ChatGPT 桌面实例的方式。
[Apple Launch Services](https://developer.apple.com/documentation/coreservices/launch_services) ·
[ChatGPT 账号切换](https://help.openai.com/en/articles/20001068-using-multiple-chatgpt-accounts-on-web-and-mobile)

| 原命令 | 现在怎么操作 |
| --- | --- |
| `gpt-dot status` | 在 Dot 个人资料的 **Computers**（电脑）中查看。 |
| `gpt-dot stop` | 在需要关闭的应用中选择 **ChatGPT > 退出 ChatGPT**。 |
| `gpt-dot restart` | 从应用菜单退出 ChatGPT，再运行 `gpt-dot start`。 |

这些原命令会显示对应的操作提示，并返回退出状态 `69`。

如果日常工作需要另一个账号，可以在网页端登录日常账号，同时让已登录的桌面端供
Dot 使用。如果两个工作流程都需要桌面端，可使用 macOS 的独立用户账号和快速用户
切换，并在相应的 macOS 会话中通过官方桌面端登录。切换用户后 Dot 能否持续访问
尚未验证，使用前请在 Dot 个人资料的 **Computers** 中确认。
[Apple 的快速用户切换指南](https://support.apple.com/guide/mac-help/switch-quickly-between-users-mchlp2439/mac)

## 开发

执行 `./tests/cli.sh` 可在隔离的 `PATH` 中测试命令，测试用替身模拟 macOS
启动命令。GitHub Actions 工作流配置为在 macOS 上运行同样的检查。提交和审查规范见
[Contributing](CONTRIBUTING.md)。
