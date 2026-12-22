import 'package:flutter_test/flutter_test.dart';

import 'src/router_test.dart' as router_test;
import 'src/services/app_navigation_service_impl_test.dart' as app_navigation_service_impl_test;

void main() {
  group('MergeDependencies Package Tests', () {
    router_test.main();
    app_navigation_service_impl_test.main();
  });
}
