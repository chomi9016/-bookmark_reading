# 책갈피 (bookmark_reading)

읽은 책과 읽고 있는 책을 기록하고, 별점·한 줄 평·기억하고 싶은 문장을 남기는 개인 독서 기록 앱입니다.
Flutter로 만들었고 Android와 iOS(iPhone, iPad)에서 동작합니다.

| 항목 | 값 |
|---|---|
| 앱 표시 이름 | 책갈피 |
| 프로젝트 이름 | bookmark_reading |
| 조직 | com.reading |
| 번들 ID / 패키지 이름 | com.reading.bookmark_reading (iOS: com.reading.bookmarkReading) |

## 기능
- 책 등록·수정·삭제(되돌리기 가능): 제목, 저자, 상태(읽고 싶은 책/읽는 중/다 읽음), 시작일, 완독일, 쪽수, 별점, 태그, 한 줄 평, 기억하고 싶은 문장, 메모
- 책 표지나 책 속 페이지 사진 붙이기(카메라 또는 앨범)
- 올해 독서 목표와 달성률, 올해 다 읽은 책이 꽂히는 책장
- 통계: 올해 완독 권수, 읽은 쪽수, 평균 별점, 월별 완독 그래프
- 상태별 보기, 검색, 정렬(최근 순, 별점 높은 순, 제목 순)
- 백업 파일(JSON) 내보내기/가져오기. 사진은 백업에 들어가지 않습니다.
- 로그인 없이 기기 안에만 저장. 라이트/다크 모드 지원

## 기술 스택
- Flutter stable, Dart 3, Null-safety
- 상태 관리: flutter_riverpod
- 저장: 앱 문서 폴더의 JSON 파일(library.json), 사진은 photos/ 폴더
- 패키지: path_provider, image_picker, share_plus, file_picker, flutter_localizations
- 홈 화면 위젯, 백그라운드 작업(WorkManager), 푸시 알림은 쓰지 않습니다.

## 빌드 방법 (GitHub Actions)
PC에 Flutter를 설치할 필요가 없습니다.

1. GitHub에서 새 저장소를 만듭니다.
2. 이 폴더 안의 파일을 모두 올립니다. 숨김 폴더인 `.github` 폴더도 꼭 함께 올려야 합니다.
3. 파일을 올리면(push) 빌드가 자동으로 시작됩니다. 저장소의 **Actions** 탭 → **Build Android & iOS** → **Run workflow** 버튼으로 직접 실행할 수도 있습니다.
4. 빌드가 끝나면 그 실행 화면 아래 **Artifacts**에서 내려받습니다.
   - `bookmark-android-apk` → `bookmark_reading.apk`
   - `bookmark-ios-unsigned-ipa` → `bookmark_reading-unsigned.ipa`

`android/`와 `ios/` 폴더는 저장소에 올리지 않습니다. 빌드할 때마다 `scripts/prepare_platforms.sh`가 새로 만들고 다음 작업을 자동으로 합니다.
- 앱 이름(책갈피)과 아이콘 적용
- iOS Info.plist에 카메라·사진 권한 문구 넣기 (`scripts/patch_ios_plist.py`)
- AndroidManifest에서 쓰지 않는 권한 빼기

## 권한 정리
| 기능 | Android | iOS Info.plist |
|---|---|---|
| 카메라로 사진 찍기 | 권한 없음 (시스템 카메라 앱 사용) | NSCameraUsageDescription |
| 앨범에서 사진 고르기 | 권한 없음 (시스템 사진 선택기) | NSPhotoLibraryUsageDescription |
| 백업 파일 가져오기 | 권한 없음 (시스템 파일 선택기) | 필요 없음 |
| 백업 파일 내보내기 | 권한 없음 (공유 시트) | 필요 없음 |

## 설치
- **Android**: APK 파일을 휴대폰으로 옮겨 실행합니다. "출처를 알 수 없는 앱 설치"를 허용하라는 안내가 나오면 허용합니다.
- **iPhone/iPad**: unsigned IPA는 그대로 설치되지 않습니다. Sideloadly나 AltStore로 본인 Apple ID 서명을 거쳐 설치합니다. 무료 Apple ID는 7일마다 다시 설치해야 하고, 계속 쓰려면 Apple 개발자 계정(유료)이 필요합니다.
