import 'package:flutter_test/flutter_test.dart';

import 'src/auth_container_test.dart' as auth_container_test;
import 'src/data/datasource/auth_local_data_source_test.dart' as auth_local_data_source_test;
import 'src/data/datasource/auth_remote_data_source_test.dart' as auth_remote_data_source_test;
import 'src/data/models/user_model_test.dart' as user_model_test;
import 'src/data/repository/auth_repository_test.dart' as auth_repository_test;
import 'src/di/auth_injection_test.dart' as auth_injection_test;
import 'src/domain/usecases/login_test.dart' as login_test;
import 'src/domain/usecases/otp_login_test.dart' as otp_login_test;
import 'src/presentation/login/bloc/login_bloc_test.dart' as login_bloc_test;
import 'src/presentation/login/login_page_test.dart' as login_page_test;
import 'src/presentation/otp_login/bloc/otp_login_bloc_test.dart' as otp_login_bloc_test;
import 'src/presentation/otp_login/otp_login_page_test.dart' as otp_login_page_test;
import 'src/router/auth_router_test.dart' as auth_router_test;

void main() {
  group('Auth Module Tests', () {
    auth_container_test.main();

    // Data Layer
    group('Data Layer', () {
      user_model_test.main();
      auth_local_data_source_test.main();
      auth_remote_data_source_test.main();
      auth_repository_test.main();
    });

    // DI Layer
    group('DI Layer', auth_injection_test.main);

    // Domain Layer
    group('Domain Layer', () {
      login_test.main();
      otp_login_test.main();
    });

    // Presentation Layer
    group('Presentation Layer', () {
      login_bloc_test.main();
      login_page_test.main();
      otp_login_bloc_test.main();
      otp_login_page_test.main();
    });

    // Router Layer
    group('Router Layer', auth_router_test.main);
  });
}
