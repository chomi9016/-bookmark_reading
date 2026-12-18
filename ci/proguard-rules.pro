# ===== 책갈피 (bookmark_reading) release 규칙 =====

# Flutter 엔진 / 플러그인
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Play Core (Flutter deferred components 참조 경고 방지)
-dontwarn com.google.android.play.core.**

# sqflite (휴대폰 내부 DB 저장)
-keep class com.tekartik.sqflite.** { *; }

# ----- WorkManager 계열 (home_widget, workmanager 등) -----
# 지금은 쓰지 않지만, 나중에 추가해도 release에서 시작하자마자 종료되지 않도록 미리 넣어 둠
-keep class androidx.work.** { *; }
-keep class * extends androidx.work.Worker
-keep class * extends androidx.work.ListenableWorker {
    public <init>(android.content.Context, androidx.work.WorkerParameters);
}
-keep class androidx.startup.** { *; }
-keep class es.antonborri.home_widget.** { *; }
-keep class dev.fluttercommunity.workmanager.** { *; }
-dontwarn androidx.work.**

# Kotlin 메타데이터
-keep class kotlin.Metadata { *; }
-dontwarn kotlinx.**
