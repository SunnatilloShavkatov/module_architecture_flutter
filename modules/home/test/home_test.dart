import 'package:flutter_test/flutter_test.dart';

import 'src/data/datasource/home_local_data_source_test.dart' as local_data_source_test;
import 'src/data/datasource/home_remote_data_source_test.dart' as remote_data_source_test;
import 'src/data/models/home_appointment_model_test.dart' as appointment_model_test;
import 'src/data/models/home_business_model_test.dart' as business_model_test;
import 'src/data/models/home_category_model_test.dart' as category_model_test;
import 'src/data/repository/home_repository_impl_test.dart' as repository_test;
import 'src/di/home_injection_test.dart' as injection_test;
import 'src/domain/usecases/get_home_appointments_test.dart' as get_home_appointments_test;
import 'src/domain/usecases/get_home_businesses_test.dart' as get_home_businesses_test;
import 'src/domain/usecases/get_home_categories_test.dart' as get_home_categories_test;
import 'src/home_container_test.dart' as container_test;
import 'src/presentation/main/bloc/home_bloc_test.dart' as bloc_test;
import 'src/router/home_router_test.dart' as router_test;

void main() {
  group('Home Module Tests', () {
    container_test.main();
    injection_test.main();
    router_test.main();
    local_data_source_test.main();
    remote_data_source_test.main();
    appointment_model_test.main();
    business_model_test.main();
    category_model_test.main();
    repository_test.main();
    get_home_appointments_test.main();
    get_home_businesses_test.main();
    get_home_categories_test.main();
    bloc_test.main();
  });
}
