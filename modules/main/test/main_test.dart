import 'package:flutter_test/flutter_test.dart';

import 'src/di/main_injection_test.dart' as injection_test;
import 'src/main_container_test.dart' as container_test;
import 'src/presentation/main/main_page_test.dart' as main_page_test;
import 'src/router/main_router_test.dart' as router_test;

void main() {
  group('Main Module Tests', () {
    container_test.main();
    injection_test.main();
    router_test.main();
    main_page_test.main();
  });
}
