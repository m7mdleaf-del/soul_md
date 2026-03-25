# MediaPipe ProGuard Rules
-keep class com.google.mediapipe.** { *; }
-dontwarn com.google.mediapipe.**

# Protobuf ProGuard Rules
-keep class com.google.protobuf.** { *; }
-dontwarn com.google.protobuf.**

# Flutter Gemma specific if any
-keep class com.fluttergemma.** { *; }
