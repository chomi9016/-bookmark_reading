"""iOS Info.plist에 앱 이름과 권한 안내 문구를 넣는다.

권한 문구가 없으면 iOS는 카메라·앨범을 여는 순간 앱을 강제로 종료한다.
이 앱이 쓰는 기능: 카메라(사진 찍기), 사진 보관함(사진 고르기), 파일 앱(백업 가져오기, 권한 문구 불필요)
"""
import plistlib
import sys
from pathlib import Path

app_name = sys.argv[1] if len(sys.argv) > 1 else "책갈피"
path = Path(__file__).resolve().parent.parent / "ios" / "Runner" / "Info.plist"

with path.open("rb") as f:
    plist = plistlib.load(f)

plist["CFBundleDisplayName"] = app_name
plist["NSCameraUsageDescription"] = "책 표지나 기억하고 싶은 페이지를 찍어 독서 기록에 붙이기 위해 카메라를 사용합니다."
plist["NSPhotoLibraryUsageDescription"] = "사진 보관함에 있는 책 사진을 골라 독서 기록에 붙이기 위해 사진에 접근합니다."
plist["ITSAppUsesNonExemptEncryption"] = False
# 사용하지 않는 권한 문구는 넣지 않는다 (예: 마이크, 위치)
for unused in ("NSMicrophoneUsageDescription", "NSLocationWhenInUseUsageDescription"):
    plist.pop(unused, None)

with path.open("wb") as f:
    plistlib.dump(plist, f)

print("Info.plist updated:")
for k in ("CFBundleDisplayName", "NSCameraUsageDescription", "NSPhotoLibraryUsageDescription"):
    print(f"  {k} = {plist[k]}")
