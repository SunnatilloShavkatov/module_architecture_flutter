import 'package:core/src/enums/app_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exactly one AppStatus getter is true for every status', () {
    List<bool> flags(AppStatus status) => [
      status.isInitial,
      status.isLoading,
      status.isSuccess,
      status.isLogout,
      status.isFailure,
    ];

    for (final status in AppStatus.values) {
      expect(flags(status), [for (final value in AppStatus.values) value == status], reason: status.name);
    }
  });
}
