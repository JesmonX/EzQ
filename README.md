<p align="center"><img src="web/icon.png" width="108" alt="EzQ"></p>
<h1 align="center">EzQ · EazyQuit</h1>
<p align="center">Select multiple Mac apps and request a normal quit, one app at a time.</p>
<p align="center"><a href="https://ezq.2h3ngy4n.space">交互演示</a> · <a href="https://github.com/JesmonX/EzQ/releases/latest">下载</a> · <a href="https://github.com/JesmonX/EzQ/issues">问题反馈</a></p>

## 从菜单栏批量退出应用

点击菜单栏的 Q，搜索、勾选应用，或全选搜索结果。点「退出所选应用」核对完整列表，再点「确认退出」。面板收起后队列仍会运行，再次点击图标即可查看进度。

- **正常退出**　通过 AppKit 的 `NSRunningApplication.terminate()` 逐个发送请求，等到实际退出再继续。不会超时强退。
- **保留控制权**　遇到保存提示时，到对应应用处理。取消退出或应用无响应时，回到 EzQ 跳过或停止。已发出的请求无法撤回。
- **仅驻留菜单栏**　前台页显示普通应用（含隐藏窗口的应用），后台页显示独立菜单栏等应用，排除系统服务、内嵌助手和 EzQ。切换页面时清空选择，避免跨页误退。点击「退出 EzQ」结束工具本身。
- **登录时启动**　在面板底部开启，默认关闭。若 macOS 要求批准，请在系统设置的登录项中允许 EzQ。
- **本地运行**　SwiftUI 和 AppKit 实现，无第三方运行依赖，无需辅助功能权限。

是否提示保存由目标应用决定。请先保存重要工作。

## 安装

从 [Releases](https://github.com/JesmonX/EzQ/releases/latest) 下载 Universal ZIP，解压后将 EzQ.app 放进「应用程序」。支持 macOS 14 及以上，包含 Intel 与 Apple Silicon 架构。界面为简体中文。

当前版本使用 ad hoc 签名，未经 Apple 公证。macOS 可能阻止首次打开。请核对发布页的 SHA-256，或自行从源码构建。无需关闭系统安全保护。

## Build and test

On macOS with Xcode 16 or newer and Swift 6, run the following in a graphical login session.

```sh
bash build.sh
open EzQ.app
bash test.sh
```

The test launches three temporary fixture apps. One refuses the first request. The test checks that the second app stays open until the first is skipped, then verifies normal termination. It also checks background app termination and selection isolation between pages. It never targets your existing apps.

The static product site is in [web](web/). See also [Aieyes](https://aieyes.2h3ngy4n.space/zh-CN/) and [2h3ngy4n](https://2h3ngy4n.space/).
