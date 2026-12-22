import 'package:flutter_test/flutter_test.dart';

import 'src/data/datasource/notifications_remote_data_source_test.dart' as remote_data_source_test;
import 'src/data/models/notification_model_test.dart' as model_test;
import 'src/data/repository/notifications_repository_impl_test.dart' as repository_test;
import 'src/di/notifications_injection_test.dart' as injection_test;
import 'src/domain/interactor/get_unread_notifications_count_interactor_test.dart' as interactor_test;
import 'src/domain/usecases/clear_all_notifications_test.dart' as clear_all_notifications_test;
import 'src/domain/usecases/get_notifications_test.dart' as usecase_test;
import 'src/domain/usecases/get_unread_notifications_count_test.dart' as get_unread_notifications_count_test;
import 'src/domain/usecases/mark_notification_as_read_test.dart' as mark_notification_as_read_test;
import 'src/notifications_container_test.dart' as container_test;
import 'src/presentation/notifications/bloc/notifications_bloc_test.dart' as bloc_test;
import 'src/presentation/notifications/factory/notification_item_factory_test.dart' as notification_item_factory_test;
import 'src/presentation/notifications/notifications_page_test.dart' as notifications_page_test;
import 'src/presentation/notifications_filter_sheet/args/notifications_filter_args_test.dart' as filter_args_test;
import 'src/router/notifications_router_test.dart' as router_test;

void main() {
  group('Notifications Module Tests', () {
    container_test.main();
    injection_test.main();
    router_test.main();
    remote_data_source_test.main();
    model_test.main();
    repository_test.main();
    usecase_test.main();
    clear_all_notifications_test.main();
    get_unread_notifications_count_test.main();
    mark_notification_as_read_test.main();
    interactor_test.main();
    bloc_test.main();
    notification_item_factory_test.main();
    notifications_page_test.main();
    filter_args_test.main();
  });
}
