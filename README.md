# Turn Off Screen

一个极简的 Windows 小工具：一键熄灭屏幕，或先锁屏再熄灭屏幕。

**零后台进程、零网络请求、零注册表写入。** 全部代码就是几行 PowerShell，任何人 30 秒就能读完并确认它做了什么、没做什么。

## 仓库地址

- Gitee（国内推荐）：https://gitee.com/leadalltheway/turn-off-screen
- GitHub：https://github.com/leadalltheway/turn-off-screen

两处内容一致，MIT 协议开源。

## 它能做什么

| 功能 | 说明 |
|---|---|
| 一键关屏 | 立即熄灭显示器，不锁屏、不休眠、不关机。动一下鼠标或按键即恢复 |
| 锁屏并关屏 | 先锁定工作站，再熄灭显示器。适合离开工位时使用 |
| 快捷键 | 默认 `Ctrl+Alt+O` 关屏，`Ctrl+Alt+L` 锁屏并关屏，可自行修改 |

## 截图

![关屏图标](icons/turn-off-screen-preview.png)

![锁屏并关屏图标](icons/lock-and-turn-off-screen-preview.png)

## 安装

**下载 `dist/一键安装.bat` 一个文件（约 45 KB），双击即可——不用解压，不用安装程序。**

这个文件把脚本和图标全部内嵌在自身里，双击后自动释放到 `%LOCALAPPDATA%\TurnOffScreen\` 并在桌面建好两个带图标的快捷方式。安装完，桌面出现两个快捷方式，快捷键同时生效。

开发者如需逐行审计代码，可以用源码包（本仓库）：双击根目录的 `install.bat`，逻辑与单文件版完全相同。`dist/TurnOffScreen-v1.0.zip` 是同一套文件的压缩包版本，供偏好分目录结构的人使用。

安装器会做三件事：

- 在 `%LOCALAPPDATA%\TurnOffScreen\` 创建目录并复制脚本与图标；
- 在桌面创建两个快捷方式；
- 为快捷方式绑定快捷键。

## 使用

- **双击桌面快捷方式**，或直接按快捷键。
- 修改快捷键：右键桌面快捷方式 → 属性 → 快捷方式选项卡 → 快捷键栏 → 输入新的组合键 → 确定。
- 恢复屏幕：移动鼠标或按任意键；若使用锁屏版本，需要重新输入密码。

## 卸载

右键 `%LOCALAPPDATA%\TurnOffScreen\uninstall.ps1` → 使用 PowerShell 运行，它会删除桌面快捷方式和安装目录。也可以直接运行项目根目录的 `uninstall.ps1`。

## 原理

核心只有一行 Win32 API 调用：

```powershell
Add-Type -Namespace Win32 -Name User32 -MemberDefinition '[DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);'
[Win32.User32]::SendMessage([IntPtr]0xffff, 0x0112, 0xf170, 2)
```

- `0x0112` 是 `WM_SYSCOMMAND` 消息；
- `0xF170` 是 `SC_MONITORPOWER` 命令；
- 最后一个参数 `2` 表示关闭显示器（`1` 为低功耗待机，`-1` 为点亮）。

锁屏版本在此之前多一步 `rundll32.exe user32.dll,LockWorkStation`。

快捷键由 Windows 快捷方式文件（`.lnk`）的 HotKey 字段实现，由系统外壳直接响应，**没有常驻进程在后台监听按键**——这是本工具"静默、省电"的根本原因。程序只在你按下快捷键的那一瞬间启动，执行完立即退出。

### 为什么没有黑色命令行窗口

如果快捷方式直接指向 `powershell.exe`，Windows 会先为它创建一个控制台窗口，PowerShell 启动后才处理 `-WindowStyle Hidden` 参数——所以会闪一下黑框。

本工具用系统自带的 `wscript.exe` 作为启动宿主（它是图形程序，本身不创建控制台），由它执行一个几行的 `.vbs`，再由 `.vbs` 以隐藏窗口方式调用 PowerShell。这样 PowerShell 进程从创建起就是隐藏的，**黑框完全不出现**。VBScript 同样只读、无网络、无注册表写入。

## 隐私与安全

- 不联网、不上传、不收集任何数据；
- 不写入注册表，不修改系统设置；
- 不安装服务、驱动或计划任务；
- 不含混淆代码，全部逻辑如上所示，可逐行审计；
- 图标由代码绘制，无第三方素材版权问题。

唯一的系统交互是在按下快捷键时调用一次 `SendMessage`，屏幕恢复由用户按键触发。

## 兼容性

- Windows 7 及以上（需要 PowerShell 2.0+，现代 Windows 均自带）；
- 不依赖 .NET Framework 之外的任何运行时；
- 不需要管理员权限。

## 文件结构

```
turn-off-screen/
├── install.bat                    # 双击安装入口
├── install.ps1                    # 安装逻辑
├── uninstall.ps1                  # 卸载逻辑
├── src/
│   ├── turn-off-screen.ps1        # 关屏脚本
│   ├── turn-off-screen.vbs        # 关屏静默启动器
│   ├── lock-and-turn-off-screen.ps1  # 锁屏并关屏脚本
│   └── lock-and-turn-off-screen.vbs  # 锁屏并关屏静默启动器
├── icons/
│   ├── turn-off-screen.ico
│   ├── lock-and-turn-off-screen.ico
│   ├── turn-off-screen-preview.png
│   └── lock-and-turn-off-screen-preview.png
├── README.md
└── LICENSE
```

## License

MIT。详见 [LICENSE](LICENSE)。
