import 'package:flutter_test/flutter_test.dart';

import 'src/buttons/custom_loading_button_test.dart' as custom_loading_button_test;
import 'src/gap/gap_test.dart' as gap_test;
import 'src/inputs/masked_text_input_formatter_test.dart' as masked_text_input_formatter_test;
import 'src/inputs/money_text_input_formatter_test.dart' as money_text_input_formatter_test;
import 'src/inputs/upper_case_number_text_formatter_test.dart' as upper_case_number_text_formatter_test;
import 'src/options/app_options_test.dart' as app_options_test;

void main() {
  group('Components Package Tests', () {
    custom_loading_button_test.main();
    gap_test.main();
    masked_text_input_formatter_test.main();
    money_text_input_formatter_test.main();
    upper_case_number_text_formatter_test.main();
    app_options_test.main();
  });
}
