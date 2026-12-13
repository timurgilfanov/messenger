# Development Commands

## Building and Testing
```bash
# Build the project
./gradlew build

# Run unit tests across all modules (JVM + Android library + app)
./gradlew testAllMockDebugUnitTests
./gradlew testAllProductionReleaseUnitTests

# Run unit tests for specific flavors (app module only)
./gradlew testDevDebugUnitTest
./gradlew testStagingDebugUnitTest
./gradlew testProductionDebugUnitTest

# Run unit tests for a single JVM module
./gradlew :core:domain:test

# Run instrumentation tests
./gradlew connectedDebugAndroidTest                        # all modules androidTest 
./gradlew connectedMockDebugAndroidTest                    # :app androidTest
./gradlew :feature:auth:connectedDebugAndroidTest          # :feature:auth androidTest

# Run tests with coverage
./gradlew testAllMockDebugUnitTests -Pcoverage

# Run a single test class
./gradlew testMockDebugUnitTest --tests "ClassName"
./gradlew connectedDebugAndroidTest -Pandroid.testInstrumentationRunnerArguments.class=ClassName

# Run a single test method
./gradlew testMockDebugUnitTest --tests "ClassName.testMethodName"

# Run tests by category (property-based approach)
./gradlew testAllMockDebugUnitTests -PtestCategory=timur.gilfanov.messenger.annotations.Architecture
./gradlew testAllMockDebugUnitTests -PtestCategory=timur.gilfanov.messenger.annotations.Unit
./gradlew testAllMockDebugUnitTests -PtestCategory=timur.gilfanov.messenger.annotations.Component
./gradlew testAllMockDebugUnitTests -PtestCategory=timur.gilfanov.messenger.annotations.Feature
./gradlew connectedDebugAndroidTest -Pannotation=timur.gilfanov.messenger.annotations.FeatureTest
./gradlew connectedMockDebugAndroidTest -Pannotation=timur.gilfanov.messenger.annotations.ApplicationTest

# Exclude specific categories
./gradlew testAllMockDebugUnitTests -PexcludeCategory=timur.gilfanov.messenger.annotations.Architecture

# Pre-commit checks
./gradlew preCommit                   # Run all pre-commit checks (checks staged files)
                                      # IMPORTANT: Run this before committing when changes are ready for compilation and testing
./gradlew preCommit -Pforce           # Run all checks unconditionally
```

## Code Quality
```bash
# Auto-format code with ktlint and use detekt to static analysis with autocorrection
./gradlew ktlintFormat detekt --auto-correct

# Run kover test coverage
./gradlew koverXmlReportMockDebug
```

### Code Quality Tools
- **Detekt**: Static analysis with custom rules in `config/detekt/detekt.yml`
- **Ktlint**: Code formatting with Compose rules
- **Kover**: Test coverage reporting
- **Custom Rules**: Compose-specific detekt and ktlint rules enabled

## Test Categories with Coverage
```bash
# Run specific test categories with coverage
./gradlew testAllMockDebugUnitTests -PtestCategory=timur.gilfanov.messenger.annotations.Unit -Pcoverage
./gradlew testAllMockDebugUnitTests -PtestCategory=timur.gilfanov.messenger.annotations.Component -Pcoverage

# Generate category-specific coverage reports
./gradlew koverXmlReportMockDebug && ./gradlew generateCategorySpecificReports -PtestCategory=timur.gilfanov.messenger.annotations.Unit
```

## Java Version
The project uses Java 17 in two independent places. Keep them on the same version.

| What | Configured in | Effect |
|------|---------------|--------|
| Build toolchain (Java/Kotlin compilation, source/target level, JVM unit tests) | `javaVersion` in `gradle/libs.versions.toml`, used by every module's `toolchain` / `jvmToolchain` | Bytecode and test JVM are identical on every machine |
| Gradle daemon JVM (the JVM that runs Gradle and AGP) | `gradle/gradle-daemon-jvm.properties` | Gradle runs on 17 regardless of `JAVA_HOME`, the CI runner's default JDK, or an IDE's bundled JDK |

The `org.gradle.toolchains.foojay-resolver-convention` plugin in `settings.gradle.kts` downloads a missing JDK into `~/.gradle/jdks`, for both the toolchain and the daemon. Any installed JDK can launch `./gradlew`; Gradle 8.13 itself cannot run on Java 25+, which is why the daemon is pinned.

### Updating the Java version
```bash
# 1. Build toolchain: edit javaVersion in gradle/libs.versions.toml
# 2. Daemon JVM: regenerate the criteria file (also refreshes download URLs)
./gradlew updateDaemonJvm --jvm-version=<N>
# 3. Verify
./gradlew --version          # "Daemon JVM: Compatible with Java <N>"
```
Also update `java-version` in the `actions/setup-java` steps in `.github/workflows/*.yml` so CI stays consistent, and check that the Gradle and AGP versions support the new Java version.
