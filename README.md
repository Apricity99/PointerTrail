# PointerTrail · 鼠标拖尾

在大屏幕或多台显示器之间找不到鼠标时，轻轻移动一下，沿着彩色轨迹就能找到指针。停下后，拖尾会在半秒内消失。

**[下载 macOS 安装包](https://github.com/Apricity99/PointerTrail/releases/download/v1.0.0/PointerTrail-1.0.0-universal.dmg)** · [v1.0.0 发布说明与校验值](https://github.com/Apricity99/PointerTrail/releases/tag/v1.0.0) · macOS 14+ · Apple 芯片和 Intel

![鼠标沿着横向的 8 字轨迹穿过深浅背景，依次展示亮青色、金黄色和玫红色拖尾](docs/preview.gif)

## 快速开始

1. 下载并打开上方 DMG，将 PointerTrail 拖到 Applications（应用程序）。
2. 弹出磁盘映像，从「应用程序」启动「鼠标拖尾」。
3. 移动鼠标即可看到拖尾。点击菜单栏的**箭头图标**调整设置。应用没有主窗口，也不在程序坞显示。

安装包使用临时签名，未经 Apple 公证。若 macOS 无法验证开发者，请先核对发布页的 SHA-256。确认来源可信且文件完整后，可按 [Apple 官方指引](https://support.apple.com/zh-cn/102445) 操作。

## 调整拖尾

- **颜色**可选亮青色、金黄色和玫红色。深色描边和白色细线让轨迹在深浅背景上都容易辨认。
- **长度**同时影响轨迹的最长保留时间和最大长度。默认使用亮青色、中档。
- 取消勾选**启用鼠标拖尾**可以暂停。选择**退出鼠标拖尾**可完全关闭应用。

| 档位 | 最长保留时间 | 最大长度 |
| --- | ---: | ---: |
| 短 | 0.18 秒 | 145 pt |
| 中 | 0.32 秒 | 275 pt |
| 长 | 0.50 秒 | 460 pt |

## 实现与隐私

PointerTrail 用 Swift、AppKit 和 Core Graphics 编写，无第三方依赖。每块屏幕都有独立的透明窗口。窗口忽略鼠标事件，无法获取键盘焦点。连接或移除显示器后，应用会重新匹配屏幕布局。

应用通过 `NSEvent.mouseLocation` 获取指针位置。轨迹仅在内存中短暂保留，本地偏好设置只保存颜色和长度。应用无需联网，不截屏，也不记录按键。上方动图用模拟路径和应用自身的绘制函数生成。

## 从源码构建与检查

需要 Xcode 或命令行工具。若尚未安装，在终端运行 `xcode-select --install`，安装完成后执行下列命令。

```sh
git clone https://github.com/Apricity99/PointerTrail.git
cd PointerTrail
make run
```

- `make build` 在本机编译并对应用进行临时签名。
- `make check` 在已登录的 macOS 桌面会话中检查三档轨迹的绘制、长度上限、淡出、指针跳跃和各显示器的窗口设置。
- `make run` 编译并启动应用。

已在 Apple 芯片的 Mac 上使用 macOS 26.6.2 和两块显示器测试。

## English

PointerTrail is a native macOS menu bar app that helps you locate your pointer across displays. A short, high-contrast trail follows the pointer and fades when it stops. The overlay lets clicks pass through and never takes keyboard focus.

[Download the universal DMG](https://github.com/Apricity99/PointerTrail/releases/download/v1.0.0/PointerTrail-1.0.0-universal.dmg) for macOS 14 or later, drag PointerTrail to Applications and launch it. The app is ad hoc signed and has not been notarized by Apple. See the [release notes](https://github.com/Apricity99/PointerTrail/releases/tag/v1.0.0) for first-launch instructions and the SHA-256 checksum.

The menu is in Simplified Chinese. Click the pointer icon in the menu bar to choose a color (**颜色**), adjust the length (**长度**), pause (**启用鼠标拖尾**), or quit (**退出鼠标拖尾**).

Run `make check` in a desktop session to test rendering and display geometry. Pointer samples stay in memory. Only the color and length preferences are saved. The app runs offline.

## License

[MIT](LICENSE) · Apricity99
