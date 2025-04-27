# Keep all Hyphenate classes to avoid missing references
-keep class com.hyphenate.** { *; }
-keep class com.easemob.** { *; }

# Flutter and Play Core split compat
-keep class com.google.android.play.core.splitcompat.** { *; }
-keep class com.google.android.play.core.splitinstall.** { *; }
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**


# Suppress warnings about missing optional vendor push SDKs
-dontwarn com.heytap.**
-dontwarn com.vivo.**
-dontwarn com.meizu.**
-dontwarn com.xiaomi.**

# Flutter-related optimizations
-keep class io.flutter.** { *; }
-dontwarn io.flutter.embedding.**
