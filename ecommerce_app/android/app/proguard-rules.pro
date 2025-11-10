# Flutter's native libraries
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugin.common.** { *; }

# Firebase (especially for networking)
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-keepnames class * implements com.google.firebase.platforminfo.LibraryVersionComponent

# Keep Google Play Core library classes (for split install / deferred components)
-keep class com.google.android.play.core.** { *; }
-keep interface com.google.android.play.core.** { *; }
