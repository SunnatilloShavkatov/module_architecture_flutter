import 'package:flutter_test/flutter_test.dart';

import 'src/data/datasource/profile_local_data_source_test.dart' as local_data_source_test;
import 'src/data/datasource/profile_remote_data_source_test.dart' as remote_data_source_test;
import 'src/data/models/profile_user_model_test.dart' as model_test;
import 'src/data/repository/profile_repository_impl_test.dart' as repository_test;
import 'src/di/profile_injection_test.dart' as injection_test;
import 'src/domain/usecases/get_profile_user_test.dart' as get_profile_user_test;
import 'src/domain/usecases/update_profile_user_test.dart' as update_profile_user_test;
import 'src/presentation/edit_profile/args/edit_profile_args_test.dart' as edit_profile_args_test;
import 'src/presentation/edit_profile/edit_profile_page_test.dart' as edit_profile_page_test;
import 'src/presentation/profile/bloc/profile_bloc_test.dart' as bloc_test;
import 'src/presentation/profile/profile_page_test.dart' as profile_page_test;
import 'src/presentation/settings/settings_page_test.dart' as settings_page_test;
import 'src/profile_container_test.dart' as container_test;
import 'src/router/profile_router_test.dart' as router_test;

void main() {
  group('Profile Module Tests', () {
    container_test.main();
    injection_test.main();
    router_test.main();
    local_data_source_test.main();
    remote_data_source_test.main();
    model_test.main();
    repository_test.main();
    get_profile_user_test.main();
    update_profile_user_test.main();
    bloc_test.main();
    edit_profile_args_test.main();
    edit_profile_page_test.main();
    profile_page_test.main();
    settings_page_test.main();
  });
}
