# Keep TensorFlow Lite (incl. GPU delegate) classes that are reached via JNI/reflection.
-keep class org.tensorflow.lite.** { *; }
-dontwarn org.tensorflow.lite.gpu.**
