import 'package:flutter_test/flutter_test.dart';

import 'src/initial_container_test.dart' as container_test;
import 'src/presentation/splash/splash_page_test.dart' as splash_page_test;
import 'src/presentation/welcome/welcome_page_test.dart' as welcome_page_test;
import 'src/router/initial_router_test.dart' as router_test;

void main() {
  group('Initial Module Tests', () {
    container_test.main();
    router_test.main();
    splash_page_test.main();
    welcome_page_test.main();
  });
}
