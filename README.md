# GitHub雷达（GitHubRadar）

装在手机上的 **GitHub 项目雷达**：搜索项目、盯版本、走镜像加速下载、直接装 APK。

为国内网络环境做的取舍——GitHub 官方接口经常拉不动，App 内置多条 API 镜像与下载反代，**自动测速择优，全链路不依赖梯子**。

![监控页](https://aka.doubaocdn.com/s/giVZVruNVu)

## 功能

- **两种检索方式**
  - 关键词：`shizuku`、`adblock`、`阅读`……
  - 项目网址：`https://github.com/RikkaApps/Shizuku`、`github.com/owner/repo`、`owner/repo`，镜像站链接也能识别
- **榜单发现**：热门 / 最近更新 / 新项目，不用先想关键词
- **版本监控**
  - 加入监控后记录当前 Release，检查到新版本在列表标红、角标计数
  - 后台定时巡检（3 / 6 / 12 / 24 小时可选），重启后自动恢复，发现新版本发系统通知
  - 可只看正式版，忽略 `pre-release`
- **Release 直装**
  - 自动识别 `.apk` 资产，按本机 ABI（arm64 / x86_64 / universal）择优，跳过 debug 包
  - 走系统 DownloadManager 下载，完成后直接拉起安装器
  - zip、源码包、`api.txt` 等其他资产正常下载
- **更新说明**：Release Notes 按 Markdown 渲染（标题、列表、代码块、引用、链接），长文可展开
- **本机版本核对**：绑定手机上已装的应用，显示「本机 v13.5.4 → 最新 v13.6.0」
- **镜像体系**
  - API 镜像与下载加速器分开测速、各自排序
  - 可手动固定线路，也可自己加镜像地址
  - 请求失败自动换下一条，带 ETag 缓存减少调用
- **GitHub 登录**
  - Personal Access Token 登录（推荐，30 秒搞定）
  - OAuth 设备码登录（需自建 OAuth App 并勾选 Enable Device Flow）
  - 登录后额度 60 → 5000 次/小时，界面显示头像与剩余额度
- **纯本地**：监控列表、Token、缓存只存在手机里，不上传任何服务器

| 详情页（版本、资产、更新说明） | 账号与镜像设置 |
| --- | --- |
| ![详情页](https://aka.doubaocdn.com/s/GmVgImLUvV) | ![设置页](https://aka.doubaocdn.com/s/Shd7RgoZ2L) |

> 截图中的数据为演示用示例数据。

## 下载安装

到 [Releases](https://github.com/Boron139/GitHubRadar/releases) 页面下载最新 `GitHubRadar-x.y.z.apk`：

1. 手机点开 APK，允许「安装未知来源应用」
2. 装完即用，不需要 Root、不需要谷歌服务

- 最低 Android 5.0（API 21），targetSdk 34
- 包名 `com.jy.ghwatch`，安装包不到 300 KB

## 使用

1. 打开 App → 「搜索」页输入软件名或项目地址
2. 点结果进详情 → 「下载并安装」
3. 详情页点「＋ 加入监控」，之后在「监控」页看版本变化
4. 想提额度：设置 → GitHub 账号 → Token 登录

首次启动会自动给镜像测速；某项显示「不可用」说明该线路当前不通，换一条或自己添加即可。

## 从源码构建

不依赖 Gradle，用 Android SDK 自带的 `aapt2 / javac / d8 / zipalign / apksigner` 手动链路，详见 [docs/BUILD.md](docs/BUILD.md)。

```bash
# 需要：JDK 11+、Android SDK build-tools 34.0.0、platforms/android-34、python3
export ANDROID_HOME=/path/to/android-sdk
./build.sh          # 产物：GitHubRadar.apk
```

打 tag 后 CI 会自动构建并把 APK 挂到 Release，见 [.github/workflows/android.yml](.github/workflows/android.yml)。

## 项目结构

```
AndroidManifest.xml     清单：权限、Activity、后台巡检 Receiver
build.sh                打包脚本（aapt2 → javac → d8 → zipalign → apksigner）
src/com/jy/ghwatch/
  MainActivity.java     WebView 壳 + JS Bridge（HTTP / 下载 / 通知 / 包管理）
  Net.java              极简 HTTP GET/POST，绕开 WebView 跨域限制
  CheckReceiver.java    后台定时巡检与更新通知
assets/
  index.html            界面骨架
  style.css             深色主题样式
  api.js                镜像测速、GitHub 接口、登录、本地存储
  app.js                页面渲染与业务逻辑（ES5，兼容旧 WebView）
res/
  drawable/icon.xml     图标（矢量，无二进制资源）
  values/strings.xml    应用名
```

## 免责声明

- 本 App 只是 GitHub 公共接口的客户端，**不托管、不分发任何第三方软件**；下载内容来自对应项目的 Release。
- 第三方 APK 的安全性由该项目作者负责，安装前请自行确认仓库可信。
- README 中出现的项目名称与截图仅作功能演示，版权归各自作者所有。

## 反馈

- Bug / 需求：[提 Issue](https://github.com/Boron139/GitHubRadar/issues/new/choose)
- 提交代码：见 [CONTRIBUTING.md](CONTRIBUTING.md)
- 历史改动：见 [CHANGELOG.md](CHANGELOG.md)

## 许可证

[MIT](LICENSE)
