# Keep classes from java.beans used by snakeyaml
-dontwarn java.beans.**
-keep class java.beans.** { *; }

# Keep snakeyaml classes
-keep class org.yaml.snakeyaml.** { *; }
