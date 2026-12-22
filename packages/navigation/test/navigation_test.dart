import 'package:flutter_test/flutter_test.dart';

import 'src/args/route_args_utils_test.dart' as route_args_utils_test;
import 'src/custom_page_route/custom_page_route_test.dart' as custom_page_route_test;
import 'src/observer/route_navigation_observer_test.dart' as route_navigation_observer_test;

void main() {
  group('Navigation Package Tests', () {
    route_args_utils_test.main();
    custom_page_route_test.main();
    route_navigation_observer_test.main();
  });
}
