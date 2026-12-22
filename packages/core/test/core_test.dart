import 'package:flutter_test/flutter_test.dart';

import 'src/concurrency/bloc_concurrency_test.dart' as bloc_concurrency_test;
import 'src/connectivity/network_info_test.dart' as network_info_test;
import 'src/core_container_test.dart' as core_container_test;
import 'src/di/app_injector_test.dart' as app_injector_test;
import 'src/di/core_injection_test.dart' as core_injection_test;
import 'src/dio_retry/retry_interceptor_test.dart' as retry_interceptor_test;
import 'src/either_test.dart' as either_test;
import 'src/enums/app_status_test.dart' as app_status_test;
import 'src/error/error_test.dart' as error_test;
import 'src/error/server_error_test.dart' as server_error_test;
import 'src/extension/box_extensions_test.dart' as box_extensions_test;
import 'src/extension/date_parse_extension_test.dart' as date_parse_extension_test;
import 'src/extension/money_format_extension_test.dart' as money_format_extension_test;
import 'src/extension/size_extension_test.dart' as size_extension_test;
import 'src/extension/sliver_count_extension_test.dart' as sliver_count_extension_test;
import 'src/extensions_test.dart' as extensions_test;
import 'src/l10n/localized_messages_test.dart' as localized_messages_test;
import 'src/local_source/local_source_test.dart' as local_source_test;
import 'src/network/network_provider_test.dart' as network_provider_test;
import 'src/services/base_listener_types_test.dart' as base_listener_types_test;
import 'src/utils_test.dart' as utils_test;

// A group per file keeps its setUp and tearDown away from the other files.
void main() {
  group('utils', utils_test.main);
  group('either', either_test.main);
  group('extensions', extensions_test.main);
  group('box_extensions', box_extensions_test.main);
  group('date_parse_extension', date_parse_extension_test.main);
  group('money_format_extension', money_format_extension_test.main);
  group('size_extension', size_extension_test.main);
  group('sliver_count_extension', sliver_count_extension_test.main);
  group('app_status', app_status_test.main);
  group('error', error_test.main);
  group('server_error', server_error_test.main);
  group('localized_messages', localized_messages_test.main);
  group('local_source', local_source_test.main);
  group('bloc_concurrency', bloc_concurrency_test.main);
  group('base_listener_types', base_listener_types_test.main);
  group('network_info', network_info_test.main);
  group('network_provider', network_provider_test.main);
  group('retry_interceptor', retry_interceptor_test.main);
  group('core_container', core_container_test.main);
  group('app_injector', app_injector_test.main);
  group('core_injection', core_injection_test.main);
}
