#!/bin/bash
# GitHub雷达 打包脚本：aapt2 -> javac -> d8 -> 合并 dex -> zipalign -> apksigner
# 依赖：JDK 11+、Android SDK build-tools 34.0.0、platforms/android-34、python3
# 用法：./build.sh   （可用环境变量覆盖 SDK / KEYSTORE / BUILD_TOOLS）
set -euo pipefail
cd "$(dirname "$0")"

SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/home/user/tools/android-sdk}}"
BT="${BUILD_TOOLS:-$SDK/build-tools/34.0.0}"
AJ="${PLATFORM_JAR:-$SDK/platforms/android-34/android.jar}"
KS="${KEYSTORE:-$HOME/.config/.android/debug.keystore}"
KS_ALIAS="${KS_ALIAS:-androiddebugkey}"
KS_PASS="${KS_PASS:-android}"
JAVAC="${JAVAC:-$(command -v javac || true)}"
[ -z "$JAVAC" ] && JAVAC="$JAVA_HOME/bin/javac"

[ -x "$BT/aapt2" ] || { echo "找不到 aapt2：$BT"; exit 1; }
[ -f "$AJ" ] || { echo "找不到 android.jar：$AJ"; exit 1; }
[ -x "$JAVAC" ] || { echo "找不到 javac，请安装 JDK 11+ 或设置 JAVA_HOME"; exit 1; }

if [ ! -f "$KS" ]; then
  echo "== 生成调试签名 =="
  mkdir -p "$(dirname "$KS")"
  keytool -genkeypair -keystore "$KS" -storepass "$KS_PASS" -keypass "$KS_PASS" \
    -alias "$KS_ALIAS" -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US" >/dev/null 2>&1
fi

rm -rf build && mkdir -p build/gen build/classes build/dex

echo "== aapt2 compile =="
"$BT/aapt2" compile --dir res -o build/resources.flata

echo "== aapt2 link =="
"$BT/aapt2" link -o build/base.apk -I "$AJ" \
  --manifest AndroidManifest.xml -A assets \
  --java build/gen -R build/resources.flata --auto-add-overlay

echo "== javac =="
find src build/gen -name "*.java" > build/sources.txt
"$JAVAC" -source 11 -target 11 -encoding UTF-8 -classpath "$AJ" \
  -d build/classes @build/sources.txt

echo "== d8 =="
find build/classes -name "*.class" > build/classes.txt
"$BT/d8" --output build/dex --lib "$AJ" --min-api 21 @build/classes.txt

echo "== 合并 dex =="
cp build/base.apk build/unsigned.apk
python3 - <<'EOF'
import zipfile, os
src, dst = 'build/unsigned.apk', 'build/merged.apk'
zin = zipfile.ZipFile(src, 'r')
zout = zipfile.ZipFile(dst, 'w', zipfile.ZIP_DEFLATED)
for item in zin.infolist():
    if item.filename.startswith('dex/'):
        continue
    zout.writestr(item, zin.read(item.filename))
with open('build/dex/classes.dex', 'rb') as f:
    zout.writestr('classes.dex', f.read())
zout.close(); zin.close()
os.remove(src)
print('merged ok', os.path.getsize(dst))
EOF

echo "== zipalign / sign =="
"$BT/zipalign" -f 4 build/merged.apk build/aligned.apk
"$BT/apksigner" sign --ks "$KS" --ks-pass "pass:$KS_PASS" --key-pass "pass:$KS_PASS" \
  --ks-key-alias "$KS_ALIAS" --out GitHubRadar.apk build/aligned.apk

"$BT/apksigner" verify --print-certs GitHubRadar.apk | head -4
ls -lh GitHubRadar.apk
