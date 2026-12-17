#!/usr/bin/env bash
# GitHub Actions에서 빌드 직전에 실행된다.
# 1) android/, ios/ 폴더가 없으면 flutter create로 만든다 (lib/ 등 기존 파일은 건드리지 않음)
# 2) 앱 이름, 아이콘, iOS 권한 문구, Android 권한을 기능에 맞게 넣는다.
set -euo pipefail

APP_NAME="책갈피"
ORG="com.reading"
PROJECT="bookmark_reading"

cd "$(dirname "$0")/.."

if [ ! -d android ] || [ ! -d ios ]; then
  flutter create --org "$ORG" --project-name "$PROJECT" --platforms android,ios .
fi

flutter pub get
dart run flutter_launcher_icons

# ---------- Android ----------
MANIFEST=android/app/src/main/AndroidManifest.xml
# 앱 표시 이름
perl -0pi -e 's/android:label="[^"]*"/android:label="'"$APP_NAME"'"/' "$MANIFEST"
# 이 앱은 Android에서 추가 권한이 필요 없다.
#  - 카메라: image_picker가 시스템 카메라 앱을 불러오므로 CAMERA 권한을 넣지 않는다.
#    (CAMERA를 선언해 놓고 허용받지 않으면 오히려 카메라 열기가 실패한다)
#  - 앨범: Android 13+ 사진 선택기를 써서 저장소 권한이 필요 없다.
# 혹시 다른 곳에서 들어간 권한이 있으면 빼 둔다.
perl -0pi -e 's/\s*<uses-permission android:name="android\.permission\.(CAMERA|READ_EXTERNAL_STORAGE|WRITE_EXTERNAL_STORAGE|READ_MEDIA_IMAGES)"\s*\/>//g' "$MANIFEST"

# ---------- iOS ----------
python3 scripts/patch_ios_plist.py "$APP_NAME"

echo "--- AndroidManifest permissions ---"
grep -n "uses-permission" "$MANIFEST" || echo "(none)"
echo "--- AndroidManifest label ---"
grep -n "android:label" "$MANIFEST"
