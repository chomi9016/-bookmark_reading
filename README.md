# 책갈피 (bookmark_reading)

읽은 책과 읽고 있는 책을 기록하고, 별점·한 줄 평·기억하고 싶은 문장을 남기는 개인 독서 기록 앱 (Android).

| 항목 | 값 |
|---|---|
| 앱 표시 이름 | 책갈피 |
| 프로젝트 이름 | bookmark_reading |
| 패키지 | com.reading.bookmark_reading |
| 상태 관리 | provider (ChangeNotifier) |
| 저장 | sqflite (휴대폰 내부 DB, 인터넷·권한 필요 없음) |
| 기기 권한 | 없음 |

## 기능
- **서재**: 읽는 중 / 다 읽음 / 읽고 싶은 으로 나눠 보기, 제목·지은이 검색
- **책 화면**: 상태 바꾸기, 읽은 쪽수(슬라이더·직접 입력), 별점, 한 줄 평, 기억하고 싶은 문장(쪽수 포함) 추가·수정·복사·삭제
- **문장**: 모든 책의 문장 모아보기와 검색
- **기록**: 연도별 완독 수, 평균 별점, 읽은 쪽수, 월별 완독 막대

## 빌드 (GitHub Actions)
1. 이 폴더 내용을 GitHub 저장소에 그대로 올립니다 (`.github` 폴더 포함).
2. push 하면 자동으로 빌드됩니다. **Actions → Build APK → Run workflow** 로 수동 실행도 됩니다.
3. 끝나면 실행 결과 화면 아래 **Artifacts → bookmark_reading-apk** 에서 APK를 받습니다.

`android/` 폴더는 빌드할 때 `flutter create`로 만들고 `ci/patch_android.py`가 앱 이름, 권한, 서명, proguard를 적용합니다.

## 서명
- 기본: `ci/bookmark-release.jks`(고정 키)로 서명해서, 새 APK를 설치하면 데이터는 그대로 두고 업데이트됩니다.
- 저장소를 공개로 둔다면 Secrets로 내 키를 쓰는 걸 권장합니다:
  `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`
  (키를 바꾸면 이전 APK 위에 업데이트할 수 없으니 처음 한 번만 정하세요.)

## 권한 · proguard 규칙
- 지금 기능에는 Android 권한이 필요 없습니다. 빌드 마지막에 APK 권한을 검사해서 기능에 없는 권한이 들어가면 빌드가 실패합니다.
- 권한이 필요한 기능을 추가하면 `ci/patch_android.py`의 `REQUIRED_PERMISSIONS`에 적습니다.
- WorkManager를 쓰는 패키지(home_widget, workmanager)는 지금 없지만, `ci/proguard-rules.pro`에 규칙을 미리 넣어서 release 빌드에 적용합니다.
