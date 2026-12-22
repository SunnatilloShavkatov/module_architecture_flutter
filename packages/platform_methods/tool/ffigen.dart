// Regenerates lib/src/bindings/platform_methods_ios.g.dart and the Objective-C wrapper
// ios/platform_methods/Sources/platform_methods_c/platform_methods_ios.m from platform_methods_api.h.
// Run from the package root: `dart run tool/ffigen.dart`.
import 'dart:io';

import 'package:ffigen/ffigen.dart';

Future<void> main() async {
  final Uri packageRoot = Platform.script.resolve('../');
  final Uri cSources = packageRoot.resolve('ios/platform_methods/Sources/platform_methods_c/');
  await FfiGenerator(
    output: Output(
      dart: DartOutput(path: packageRoot.resolve('lib/src/bindings/platform_methods_ios.g.dart')),
      objectiveCFile: cSources.resolve('platform_methods_ios.m'),
    ),
    objectiveC: const ObjectiveC(),
    input: Input(entryPoints: <Uri>[cSources.resolve('platform_methods_api.h')]),
    visitors: <Visitor>[
      Visitor(
        objCInterface: (node) {
          if (node.originalName == 'PlatformMethodsApi') {
            node.isIncluded = true;
          }
        },
      ),
    ],
  ).generate();
}
