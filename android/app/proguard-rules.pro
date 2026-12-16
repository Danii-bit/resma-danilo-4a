# Q-Tales release ProGuard rules.
#
# Flutter's own engine classes are already covered by the Flutter Gradle plugin;
# these rules only protect the app's own entry points and keep the plugin
# registrant intact when R8 runs.

-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Kotlin metadata is used by the plugin registrant reflection.
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod