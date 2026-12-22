import 'package:flutter_test/flutter_test.dart';

import 'src/presentation/internet_connection/internet_connection_page_test.dart' as internet_connection_page_test;
import 'src/presentation/not_found/not_found_page_test.dart' as not_found_page_test;
import 'src/router/system_router_test.dart' as router_test;
import 'src/system_container_test.dart' as container_test;

void main() {
  group('System Module Tests', () {
    container_test.main();
    router_test.main();
    internet_connection_page_test.main();
    not_found_page_test.main();
  });
}
