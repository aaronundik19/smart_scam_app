# The app only uses ML Kit's Latin text recognizer. The plugin also refers to
# the Chinese, Devanagari, Japanese and Korean recognizers, which are not
# included, so tell R8 not to fail on them.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
