# KeepAwake for macOS

KeepAwake 是 Apple Silicon Mac 上的菜单栏防休眠工具。它适合远程连接、后台脚本和长时间运行的 Agent 任务。

## 安装

1. 下载或克隆本仓库，把 `KeepAwake.app` 拖进「应用程序」。
2. 如需核对下载内容，在仓库根目录运行 `shasum -a 256 -c SHA256SUMS`。
3. 打开 `KeepAwake.app`。本应用采用 ad-hoc 签名。首次打开时，如 macOS 提示无法验证开发者，可以在「系统设置 → 隐私与安全性」中查看提示，确认来源后选择「仍要打开」。

## 使用

| 操作 | 效果 |
| --- | --- |
| 点击菜单栏 ☕ | 切换无限期防休眠 |
| 右键 ☕ →「定时防休眠…」 | 输入小时数，支持小数，例如 `1.5` 表示 1 小时 30 分钟 |
| 右键 ☕ →「关闭防休眠」 | 立即结束当前会话 |
| 右键 ☕ →「退出 KeepAwake」 | 结束防休眠并退出 |

定时模式在菜单栏显示剩余时间。合盖防休眠仅在接通电源时有效，具体行为仍由系统的合盖策略决定。

| 项 | 值 |
| --- | --- |
| 架构 | Apple Silicon，arm64 |
| 最低系统 | macOS 11.0 |
| Bundle ID | `com.keepawake.app` |
| 版本 | 1.0.1 |

## 构建和验证

应用使用 Swift、AppKit 和系统 `/usr/bin/caffeinate`。它离线运行，应用包只依赖系统框架和 Swift 运行库。退出或崩溃时，`caffeinate` 监测到主进程结束后释放防休眠请求。

在装有 Xcode 或 Command Line Tools 的 Apple Silicon Mac 上运行以下命令。输出路径需为新路径。

```bash
work="$(mktemp -d)"
bash scripts/build.sh "$work/KeepAwake.app"
codesign --verify --deep --strict "$work/KeepAwake.app"
xcrun vtool -show-build "$work/KeepAwake.app/Contents/MacOS/KeepAwake"

xcrun swiftc -target arm64-apple-macos11.0 Sources/WakeSession.swift tests/main.swift -o "$work/wake-tests"
"$work/wake-tests"
```

更新发布包时，用验证通过的新包替换 `KeepAwake.app`，然后重新生成 `SHA256SUMS`。

## License

MIT
