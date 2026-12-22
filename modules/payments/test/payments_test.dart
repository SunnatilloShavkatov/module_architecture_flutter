import 'package:flutter_test/flutter_test.dart';

import 'src/data/datasource/payments_remote_data_source_test.dart' as remote_data_source_test;
import 'src/data/models/payment_method_model_test.dart' as model_test;
import 'src/data/repository/payments_repository_impl_test.dart' as repository_test;
import 'src/di/payments_injection_test.dart' as injection_test;
import 'src/domain/usecases/add_payment_method_test.dart' as add_payment_method_test;
import 'src/domain/usecases/delete_payment_method_test.dart' as delete_payment_method_test;
import 'src/domain/usecases/get_payment_methods_test.dart' as get_payment_methods_test;
import 'src/payments_container_test.dart' as container_test;
import 'src/presentation/add_card/add_card_page_test.dart' as add_card_page_test;
import 'src/presentation/payment_methods/bloc/payment_methods_bloc_test.dart' as bloc_test;
import 'src/presentation/payment_methods/payment_methods_page_test.dart' as payment_methods_page_test;
import 'src/router/payments_router_test.dart' as router_test;

void main() {
  group('Payments Module Tests', () {
    container_test.main();
    injection_test.main();
    router_test.main();
    remote_data_source_test.main();
    model_test.main();
    repository_test.main();
    add_payment_method_test.main();
    delete_payment_method_test.main();
    get_payment_methods_test.main();
    bloc_test.main();
    add_card_page_test.main();
    payment_methods_page_test.main();
  });
}
