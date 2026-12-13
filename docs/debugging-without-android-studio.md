# Debugging Without Android Studio

The app can be debugged from VS Code (or the command line) by attaching a JVM debugger to the app process over JDWP.

## Prerequisites
- A running emulator or connected device (`adb devices`)
- VS Code with the **Kotlin by JetBrains** extension (`JetBrains.kotlin-server`), which ships the `intellij_jvm` debug adapter
- Gradle import in VS Code must run on a JDK supported by the project's Gradle version (Java 17). If another Gradle extension picks a newer bundled JDK, set `java.import.gradle.java.home` in your local `.vscode/settings.json`
- The import builds every `:app` variant; if the Gradle daemon runs out of heap, raise `org.gradle.jvmargs` in `~/.gradle/gradle.properties` (e.g. `-Xmx6g`) rather than in the project

## Workflow
1. Install a debuggable build: `./gradlew :app:installMockDebug`
2. Start the app waiting for a debugger and forward its JDWP port:
   ```bash
   tools/debug-wait.sh            # defaults: timur.gilfanov.messenger, .ui.activity.MainActivity, port 8700
   ```
3. In VS Code, set breakpoints and start the **Attach to Android app (JDWP 8700)** configuration from `.vscode/launch.json`.

To attach to an already running app instead, skip `am start -D` and forward the current process: `adb forward tcp:8700 jdwp:$(adb shell pidof timur.gilfanov.messenger)`.

### Command line (`jdb`)
With the port forwarded, `jdb -attach localhost:8700` works without any IDE. It operates at bytecode level, so Kotlin coroutines and inline functions are hard to follow.

## Kotlin LSP import workaround
`app/build.gradle.kts` disables `androidTest` variants of `:app` only when Gradle runs under the Kotlin LSP importer (detected by the `-Dcom.jetbrains.ls.imports.gradle=true` start parameter). Without it the import fails because the importer queries the generated `androidTest` `BuildConfig` directory before its task runs ([LSP-2546](https://youtrack.jetbrains.com/issue/LSP-2546)). Command-line builds, CI and Android Studio are unaffected. Remove the workaround once LSP-2546 is fixed.

As a consequence, `app/src/androidTest` has no code intelligence in VS Code; run instrumented tests from the command line.

## Known noise
- `Failed to call 'onVariants' in 'androidComponents' extension` in the import output is a false error from the importer ([LSP-2482](https://youtrack.jetbrains.com/issue/LSP-2482)) and can be ignored.
