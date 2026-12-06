
// smartcar-compileSdk-override
// Some Flutter plugins hardcode an old compileSdk (e.g. file_picker = 34) while their AndroidX
// dependencies (flutter_plugin_android_lifecycle) now require 36+. Raise it for every Android
// module. Appended to android/settings.gradle.kts by setup.sh; beforeProject runs before each
// project (including ones forced early by evaluationDependsOn), so ordering is not an issue.
gradle.beforeProject {
    afterEvaluate {
        val androidExt = extensions.findByName("android") ?: return@afterEvaluate
        val target = 36
        try {
            androidExt.javaClass.methods
                .first { it.name == "setCompileSdk" && it.parameterCount == 1 }
                .invoke(androidExt, target)
        } catch (e: Exception) {
            try {
                androidExt.javaClass.methods
                    .first {
                        it.name == "compileSdkVersion" &&
                            it.parameterTypes.singleOrNull() == Int::class.javaPrimitiveType
                    }
                    .invoke(androidExt, target)
            } catch (e2: Exception) {
                println("compileSdk override skipped for ${project.name}: ${e2.message}")
            }
        }
    }
}
