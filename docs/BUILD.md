# 自行构建

本项目**不使用 Gradle**，直接用 Android SDK 的命令行工具链打包，便于在只有 JDK + SDK 的环境里复现。

## 需要

| 组件 | 版本 |
| --- | --- |
| JDK | 11 或以上 |
| Android SDK Build-Tools | 34.0.0（`aapt2`、`d8`、`zipalign`、`apksigner`） |
| Android Platform | android-34（`android.jar`） |
| python3 | 用于把 `classes.dex` 合并进 APK |
| 调试签名 | 脚本会在缺失时自动生成 `~/.config/.android/debug.keystore` |

## 步骤

```bash
export ANDROID_HOME=/path/to/android-sdk
./build.sh          # 产物：GitHubRadar.apk
```

可用环境变量覆盖：`BUILD_TOOLS`、`PLATFORM_JAR`、`JAVAC`、`KEYSTORE`、`KS_ALIAS`、`KS_PASS`。

脚本做的事：

1. `aapt2 compile` 编译 `res/` 资源
2. `aapt2 link` 生成基础 APK，同时产出 `R.java`（注意要加 `--auto-add-overlay`）
3. `javac` 编译 `src/` 与生成的 `R.java`
4. `d8` 把 class 转成 `classes.dex`
5. 用 python 把 `classes.dex` 塞进 APK 根目录（aapt2 不会自己合 dex）
6. `zipalign -f 4` 对齐、`apksigner` 签名

## 常见问题

**安装时提示「解析包错误」**
`classes.dex` 没放进 APK 根目录，或 zipalign 之后又改了包内容。

**`aapt2 link` 报 resource does not override an existing resource**
漏了 `--auto-add-overlay`。

**`javac` 报 package R does not exist**
`build/gen` 里的 `R.java` 没加进编译源列表。

**图标为什么是 XML**
仓库不放二进制资源，图标用矢量 drawable 描述，`aapt2` 会编译成二进制 XML。

## 关于签名

仓库里**不含任何签名文件**。自用 debug 签名即可；要上架应用商店请自己生成正式 keystore，并妥善保管，不要提交到仓库。
