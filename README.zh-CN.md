# GPT Dot Launcher

[English](README.md)

`gpt-dot` 在 macOS 上提供两路启动。日常入口在常规会话中打开官方
ChatGPT 桌面端。Dot 入口把独立且初始为空的状态目录传给本地适配器。
能启动独立桌面实例的适配器由你提供。日常入口可继续配合已有的 CC Switch
工作流程使用。

## 快速开始

1. 将 [官方 ChatGPT 桌面端](https://chatgpt.com/download/) 安装到
   `/Applications/ChatGPT.app`，供日常入口使用。安装前可查看
   [最新 macOS 系统要求](https://help.openai.com/en/articles/9275200-downloading-the-chatgpt-macos-app)。
2. 在仓库根目录查看帮助，需要时打开日常桌面端。

   ```sh
   ./bin/gpt-dot --help
   ./bin/gpt-dot normal --foreground
   ```

3. 配置你自己的可执行 Dot 适配器。把它放在仓库外，并指定一个新的状态目录，
   确保其父目录已存在。省略第二行时，启动器默认使用
   `~/Library/Application Support/GPT Dot Launcher`。

   ```sh
   export GPT_DOT_ADAPTER="$HOME/bin/my-dot-adapter"
   export GPT_DOT_STATE_DIR="$HOME/Library/Application Support/GPT Dot Test"
   ./bin/gpt-dot status
   ./bin/gpt-dot start --foreground
   ```

   `status` 检查启动配置。首次启动会在状态目录内新建 `profile`，后续启动
   继续使用同一份配置。需要从空白状态开始时，请指定新的状态目录。

## 本地适配器

适配器需是位于绝对路径的可执行文件。它会收到配置目录的绝对路径和
启动模式（`background` 或 `foreground`）两个参数。启动器以该配置目录为工作目录，
向适配器提供 `HOME` 和 macOS 系统 `PATH`，并滤掉调用方的应用配置环境变量。
如何使用配置目录、处理启动模式和重复启动，由适配器负责。

如果后端文档明确支持 `--user-data-dir`，可以用下面的脚本传入配置目录。
请把路径换成该后端可执行文件的绝对路径，把脚本保存在仓库外，再用
`chmod u+x` 赋予执行权限。该示例由应用自行处理窗口焦点。
[Chromium 的用户资料目录文档](https://chromium.googlesource.com/chromium/src/%2B/HEAD/docs/user_data_dir.md)

```sh
#!/bin/sh
set -eu
exec "/path/to/your/profile-aware-executable" "--user-data-dir=$1"
```

ChatGPT 适配器需使用你已经在签名桌面端上验证的启动方式。如后端的辅助进程
也需要独立状态目录，适配器也要设置这些目录。OpenAI 的公开 Dot 指南说明了如何在桌面端登录并允许本地访问，
其中没有同一 macOS 用户下的桌面端配置切换接口。如果适配器忽略配置目录或激活了
日常窗口，需要另找能独立启动的后端。`gpt-dot` 的 Dot 启动入口要求提供适配器，
日常桌面端通过显式的 `normal` 命令打开。
[OpenAI 的 Dot 设置指南](https://help.openai.com/en/articles/20001530-getting-started-with-your-dot)

## 验收 ChatGPT 后端

首次验证新适配器时，请使用和两个在用实例完全隔离的备用环境。项目用真实并行
运行的测试进程验证状态文件与环境变量分离，并检查日常配置保持原样。真实
ChatGPT 适配器的登录和 Dot 连接尚未在本项目中验证。

1. 把 `GPT_DOT_STATE_DIR` 指向新路径。先按日常方式打开 ChatGPT，再在测试
   环境中运行 `gpt-dot start --foreground`。确认出现独立的第二个窗口，且
   初始未登录。如果日常窗口被激活，或新窗口显示日常账号已登录，请停止验收，
   先不要登录。
2. 在第二个桌面端的图形界面中登录，核对两个窗口使用的账号，并确认日常桌面端
   仍沿用原来的设置。
3. 在第二个桌面端打开 Dot 个人资料，在 **Computers**（电脑）下选择
   **Allow access**（允许访问）并确认。保持 Mac 在线和 ChatGPT 打开，然后
   在同一页面检查电脑是否可用。
4. 通过应用菜单退出测试用 Dot 实例，再用相同的状态目录启动。确认它恢复登录
   和连接，同时日常窗口仍可用。若需断开测试电脑，在 Dot 个人资料中选择
   **Revoke access**（撤销访问）。

## 命令参考

| 命令 | 行为 |
| --- | --- |
| `gpt-dot` 或 `gpt-dot start` | 通过已配置的适配器请求在后台启动 Dot 实例。 |
| `gpt-dot start --foreground` | 请求在前台打开 Dot 实例，便于设置。 |
| `gpt-dot normal [--foreground]` | 用日常环境打开常规 ChatGPT 桌面端。 |
| `gpt-dot status` | 检查适配器和本地配置目录。实际连接请在 **Computers**（电脑）中查看。 |
| `gpt-dot --help` | 显示帮助和示例。也可用 `help` 或 `-h`。 |

如需在当前终端直接使用 `gpt-dot`，可在仓库根目录执行
`export PATH="$PWD/bin:$PATH"`，并用 `command -v gpt-dot` 确认命令指向
仓库副本。可运行 `man ./man/gpt-dot.1` 查看[手册](man/gpt-dot.1)。

原有 `stop` 和 `restart` 命令会显示图形界面操作提示。请在目标 Dot 实例
自己的菜单中退出，再用 `gpt-dot start` 启动。

## 内置 ChatGPT 适配器预览

本地候选版包含 `bin/gpt-dot-chatgpt-adapter`。以下命令可核对程序签名和构建版本，
并运行隔离进程测试，期间不打开 ChatGPT。

```sh
./bin/gpt-dot-chatgpt-adapter --check
/usr/bin/python3 -I -B tests/chatgpt_adapter.py -v
```

在已经确认可隔离的 macOS 环境中，将 `GPT_DOT_ADAPTER` 设为
`"$PWD/bin/gpt-dot-chatgpt-adapter"`，并为 `GPT_DOT_STATE_DIR` 选择一个
父目录已存在的新路径。适配器分别管理桌面数据、缓存和辅助进程状态。
预览仅接受已审查的签名构建，`normal` 沿用常规打开方式。回退时可使用原启动器，
或恢复原适配器和对应的状态目录。两套状态均可保留。

验收需要一个和日常会话隔离的桌面环境。使用官方随附的 Codex 辅助程序进行设备码
登录，并将 `CODEX_HOME` 指向预览的私有 `profile/helper` 目录。账号或工作区需
允许设备码登录，用户在浏览器中选择目标账号。常规桌面登录链接可能被 macOS
交给默认实例，验收时应走设备码入口。
[Codex 身份验证说明](https://developers.openai.com/codex/auth)

确认测试桌面端以独立的未登录状态打开、适配器已生成私有文件存储配置后，可在
同一个终端发起设备码登录。

```sh
/usr/bin/env -i HOME="$HOME" PATH=/usr/bin:/bin:/usr/sbin:/sbin \
  CODEX_HOME="$GPT_DOT_STATE_DIR/profile/helper" \
  "/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex" \
  login --device-auth
```

后台模式会让启动器脱离终端，窗口焦点由 macOS 和桌面应用决定。前台模式会保持
终端连接，直到独立桌面进程退出。签名应用升级后，若构建版本有变化，候选版会在
预检阶段停止，保留配置目录供重新验证。

在隔离环境中，登录前确认第二个桌面实例使用新配置目录，核对辅助程序只将状态写入
自己的私有目录，再在 Dot 个人资料的 **Computers** 中启用并检查访问。
仅退出测试实例，重新打开后再次验证。真实桌面登录和 Dot 持久在线仍待验收。

## 开发

在仓库根目录运行 `./tests/cli.sh` 和 `./tests/instances.sh`。两项测试
都使用新建的测试数据，后一项会验证两个同时运行的进程。GitHub Actions
工作流配置为在 macOS 上运行这两项测试。提交和审查规范见
[Contributing](CONTRIBUTING.md)。

## 许可证

本仓库的代码和文档采用 [MIT 许可证](LICENSE)。第三方应用单独分发，适用各自的条款。
