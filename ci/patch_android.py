"""flutter create로 만든 android 폴더를 책갈피 앱 설정에 맞게 고친다.

1) 앱 표시 이름: 책갈피
2) 권한: 이 앱은 기기 권한이 필요 없으므로 main AndroidManifest에 권한을 넣지 않는다
3) release 서명: 고정 키스토어로 서명 (업데이트 설치가 끊기지 않도록)
4) proguard-rules.pro 적용 (WorkManager 계열 패키지를 나중에 추가해도 안전하도록)
"""
import pathlib
import re
import shutil
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
ANDROID = ROOT / "android"
APP = ANDROID / "app"
APP_LABEL = "책갈피"

# 기능에 필요한 Android 권한 목록 (지금은 없음).
# 기능을 추가하면서 권한이 필요해지면 여기에 넣는다. 예: "android.permission.CAMERA"
REQUIRED_PERMISSIONS: list[str] = []


def fail(msg: str) -> None:
    print(f"::error::{msg}")
    sys.exit(1)


def patch_manifest() -> None:
    manifest = APP / "src" / "main" / "AndroidManifest.xml"
    s = manifest.read_text(encoding="utf-8")
    s, n = re.subn(r'android:label="[^"]*"', f'android:label="{APP_LABEL}"', s, count=1)
    if n == 0:
        fail("AndroidManifest.xml 에서 android:label 을 찾지 못했습니다")

    # 기능과 맞지 않는 권한 제거 후, 필요한 권한만 넣는다
    s = re.sub(r"\s*<uses-permission[^>]*/>", "", s)
    if REQUIRED_PERMISSIONS:
        perms = "".join(
            f'\n    <uses-permission android:name="{p}"/>' for p in REQUIRED_PERMISSIONS
        )
        s = re.sub(r"(<manifest[^>]*>)", r"\1" + perms, s, count=1)
    manifest.write_text(s, encoding="utf-8")
    print(f"[manifest] label={APP_LABEL}, permissions={REQUIRED_PERMISSIONS or '없음'}")


def write_key_properties(store_file: str, store_pw: str, key_alias: str, key_pw: str) -> None:
    (ANDROID / "key.properties").write_text(
        f"storeFile={store_file}\nstorePassword={store_pw}\n"
        f"keyAlias={key_alias}\nkeyPassword={key_pw}\n",
        encoding="utf-8",
    )


KTS_HEADER = """
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}
"""

KTS_SIGNING = """    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

"""

GROOVY_HEADER = """
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}
"""

GROOVY_SIGNING = """    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile file(keystoreProperties['storeFile'])
            storePassword keystoreProperties['storePassword']
        }
    }

"""


def patch_gradle() -> None:
    kts = APP / "build.gradle.kts"
    groovy = APP / "build.gradle"
    if kts.exists():
        s = kts.read_text(encoding="utf-8")
        if "keystoreProperties" not in s:
            # Kotlin DSL에서는 java.util.* 를 직접 쓰면 Gradle의 java 확장으로 해석되므로 import 사용
            imports = ""
            if "import java.util.Properties" not in s:
                imports += "import java.util.Properties\n"
            if "import java.io.FileInputStream" not in s:
                imports += "import java.io.FileInputStream\n"
            s = imports + ("\n" if imports else "") + s
            s = s.replace("\nandroid {", KTS_HEADER + "\nandroid {", 1)
            s = s.replace("    buildTypes {", KTS_SIGNING + "    buildTypes {", 1)
            new_release = (
                'signingConfig = signingConfigs.getByName("release")\n'
                "            isMinifyEnabled = true\n"
                "            isShrinkResources = true\n"
                '            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")'
            )
            s, n = re.subn(
                r'signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)', new_release, s, count=1
            )
            if n == 0:
                fail("build.gradle.kts 에서 release signingConfig 줄을 찾지 못했습니다")
        kts.write_text(s, encoding="utf-8")
        print("[gradle] build.gradle.kts 서명/proguard 적용")
    elif groovy.exists():
        s = groovy.read_text(encoding="utf-8")
        if "keystoreProperties" not in s:
            s = s.replace("\nandroid {", GROOVY_HEADER + "\nandroid {", 1)
            s = s.replace("    buildTypes {", GROOVY_SIGNING + "    buildTypes {", 1)
            new_release = (
                "signingConfig signingConfigs.release\n"
                "            minifyEnabled true\n"
                "            shrinkResources true\n"
                "            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'"
            )
            s, n = re.subn(r"signingConfig\s+signingConfigs\.debug", new_release, s, count=1)
            if n == 0:
                fail("build.gradle 에서 release signingConfig 줄을 찾지 못했습니다")
        groovy.write_text(s, encoding="utf-8")
        print("[gradle] build.gradle 서명/proguard 적용")
    else:
        fail("android/app/build.gradle(.kts) 가 없습니다")


def main() -> None:
    if not APP.exists():
        fail("android 폴더가 없습니다. flutter create 를 먼저 실행하세요.")

    patch_manifest()

    # proguard 규칙 복사
    shutil.copy(ROOT / "ci" / "proguard-rules.pro", APP / "proguard-rules.pro")
    print("[proguard] android/app/proguard-rules.pro 복사")

    # 서명 키 (환경변수는 워크플로에서 넣어 줌)
    import os

    store_file = os.environ.get("KEYSTORE_PATH", "")
    if not store_file or not pathlib.Path(store_file).exists():
        fail(f"키스토어 파일이 없습니다: {store_file}")
    write_key_properties(
        store_file,
        os.environ["KEYSTORE_PASSWORD"],
        os.environ["KEY_ALIAS"],
        os.environ["KEY_PASSWORD"],
    )
    patch_gradle()


if __name__ == "__main__":
    main()
