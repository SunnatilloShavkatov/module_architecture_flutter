// Regenerates lib/src/bindings/platform_methods_api.g.dart from the compiled Kotlin facade. Run from the package root:
//   (cd example/android && ./gradlew :platform_methods:compileDebugKotlin)
//   dart run tool/jnigen.dart
import 'dart:io';

import 'package:jnigen/jnigen.dart';

Future<void> main() async {
  final Uri packageRoot = Platform.script.resolve('../');
  final Uri classes = packageRoot.resolve('example/build/platform_methods/tmp/kotlin-classes/debug/');
  if (!Directory.fromUri(classes).existsSync()) {
    stderr.writeln('No compiled classes under example/build; run the Gradle step above first.');
    exit(1);
  }
  await JniGenerator(
    input: Input(
      classPath: <Uri>[classes],
      classes: <String>['uz.plugin.platform_methods.PlatformMethodsApi'],
      backend: SummarizerBackend.asm,
    ),
    output: Output(
      // verify.sh analyzes changed files by path, which skips the excludes of analysis_options.yaml.
      preamble: '// Generated code.\n// ignore_for_file: type=lint',
      dart: DartOutput(
        path: packageRoot.resolve('lib/src/bindings/platform_methods_api.g.dart'),
        structure: OutputStructure.singleFile,
      ),
    ),
  ).generate();
}
