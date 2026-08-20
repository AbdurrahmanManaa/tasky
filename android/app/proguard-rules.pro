# 1. Broad Flutter Engine Protection
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.component.** { *; }

# 2. Complete Flutter Local Notifications Native Guard
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-dontwarn com.dexterous.flutterlocalnotifications.**

# 3. Prevent Stripping of Native Resource Assets (Global Wildcard)
-keep class **.R { *; }
-keep class **.R$raw { *; }
-keep class **.R$* {
    <fields>;
}

# 4. Protect Background Thread Methods & Entry Points
-keep class * {
    native <methods>;
}
-keepattributes *Annotation*

# 5. Service Locator and Isar Database Protection
-keep class com.michael.get_it.** { *; }
-dontwarn com.michael.get_it.**
-keep class io.isar.** { *; }
-dontwarn io.isar.**

# 6. Ignore Suppressed Framework Warnings
-dontwarn com.google.android.play.core.**
-dontwarn com.google.android.gms.**
-dontwarn com.google.errorprone.annotations.**
-dontwarn io.github.ponnamkarthik.toast.fluttertoast.**

# 7. Keep your app data models (Prevents Isar fields dropping in Release)
-keep class com.abdurrahman.tasky.** { *; }

# 8. OpenFileX Plugin Guard
-keep class com.crazecoder.openfile.** { *; }

# 9. Video Player & Chewie Native Player Guards
-keep class io.flutter.plugins.videoplayer.** { *; }
-keep class com.brentvatne.react.** { *; }

# 10. Keep Isar Embedded Classes Intact
-keep @io.isar.embedded class * { *; }
-keepclassmembers class * {
    @io.isar.** *;
}