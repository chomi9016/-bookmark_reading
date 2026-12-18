"""빌드된 APK의 권한이 앱 기능(REQUIRED_PERMISSIONS)과 맞는지 확인한다.

사용법: python3 ci/check_apk_permissions.py <aapt dump permissions 출력 파일>
"""
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from patch_android import REQUIRED_PERMISSIONS  # noqa: E402

text = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8", errors="replace")
found = sorted(set(re.findall(r"name='(android\.permission\.[A-Z_]+)'", text)))

extra = [p for p in found if p not in REQUIRED_PERMISSIONS]
missing = [p for p in REQUIRED_PERMISSIONS if p not in found]

print("APK 권한:", found or "없음")
print("기능에 필요한 권한:", REQUIRED_PERMISSIONS or "없음")
for p in extra:
    print(f"::error::기능에 없는 권한이 APK에 들어감: {p}")
for p in missing:
    print(f"::error::기능에 필요한 권한이 APK에 없음: {p}")
sys.exit(1 if extra or missing else 0)
