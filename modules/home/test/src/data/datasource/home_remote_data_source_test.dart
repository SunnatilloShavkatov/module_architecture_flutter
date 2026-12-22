import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/src/data/datasource/home_api_paths.dart';
import 'package:home/src/data/datasource/home_remote_data_source.dart';
import 'package:home/src/data/models/home_appointment_model.dart';
import 'package:home/src/data/models/home_business_model.dart';
import 'package:home/src/data/models/home_category_model.dart';
import 'package:mocktail/mocktail.dart';

class _MockNetworkProvider extends Mock implements NetworkProvider;

Matcher _throwsServerException(String key) => throwsA(
  isA<ServerException>().having((e) => e.message, 'message', LocalizedMessages.instance.tr(key, locale: 'en')),
);

void main() {
  late HomeRemoteDataSource dataSource;
  late _MockNetworkProvider mockNetworkProvider;

  When<Future<Response<List<dynamic>>>> whenGet(String path) =>
      when(() => mockNetworkProvider.fetchMethod<List<dynamic>>(path, methodType: RMethodTypes.get));

  void stubData(String path, List<dynamic>? data) =>
      whenGet(path).thenAnswer((_) async => Response(requestOptions: RequestOptions(), data: data));

  setUp(() {
    mockNetworkProvider = _MockNetworkProvider();
    when(() => mockNetworkProvider.locale).thenReturn('en');
    dataSource = HomeRemoteDataSourceImpl(mockNetworkProvider);
  });

  group('HomeRemoteDataSourceImpl', () {
    test('getCategories maps the response', () async {
      stubData(HomeApiPaths.categories, [
        {'id': 1, 'name': 'Barbershop', 'slug': 'barbershop'},
        {'id': 2, 'name': 'Spa', 'slug': 'spa', 'icon': 'spa.svg'},
      ]);

      expect(await dataSource.getCategories(), const [
        HomeCategoryModel(id: 1, name: 'Barbershop', slug: 'barbershop'),
        HomeCategoryModel(id: 2, name: 'Spa', slug: 'spa', icon: 'spa.svg'),
      ]);
    });

    test('getBusinesses maps the response', () async {
      stubData(HomeApiPaths.activeBusinesses, [
        {'id': 7, 'name': 'Test Barber', 'rating': 4},
      ]);

      final result = await dataSource.getBusinesses();

      expect(result.single, isA<HomeBusinessModel>());
      expect(result.single.id, '7');
      expect(result.single.name, 'Test Barber');
      expect(result.single.rating, 4.0);
    });

    test('getMyAppointments maps the response', () async {
      stubData(HomeApiPaths.clientAppointments, [
        {'id': 3, 'status': 'CONFIRMED', 'startTime': '2024-06-15T10:00:00.000', 'totalPrice': 50},
      ]);

      final result = await dataSource.getMyAppointments();

      expect(result.single, isA<HomeAppointmentModel>());
      expect(result.single.id, 3);
      expect(result.single.status, 'CONFIRMED');
      expect(result.single.startTime, DateTime(2024, 6, 15, 10));
    });

    final Map<String, (String, Future<List<Object>> Function())> requests = {
      'getCategories': (HomeApiPaths.categories, () => dataSource.getCategories()),
      'getBusinesses': (HomeApiPaths.activeBusinesses, () => dataSource.getBusinesses()),
      'getMyAppointments': (HomeApiPaths.clientAppointments, () => dataSource.getMyAppointments()),
    };

    for (final MapEntry(key: name, value: (path, request)) in requests.entries) {
      group('$name error handling', () {
        test('returns an empty list when data is null', () async {
          stubData(path, null);

          expect(await request(), isEmpty);
        });

        test('rethrows ServerException unchanged', () async {
          const exception = ServerException(message: 'Unavailable', statusCode: 503);
          whenGet(path).thenThrow(exception);

          await expectLater(request, throwsA(same(exception)));
        });

        test('rethrows other exceptions unchanged', () async {
          final exception = Exception('Unexpected');
          whenGet(path).thenThrow(exception);

          await expectLater(request, throwsA(same(exception)));
        });

        test('maps FormatException to ServerException', () async {
          whenGet(path).thenThrow(const FormatException('Bad format'));

          await expectLater(request, _throwsServerException(LocalizationKeys.formatException));
        });

        test('maps a wrong field type to ServerException', () async {
          stubData(path, [
            {'id': 1, 'name': 1, 'status': 1},
          ]);

          await expectLater(request, _throwsServerException(LocalizationKeys.typeError));
        });

        test('maps other errors to ServerException', () async {
          whenGet(path).thenThrow(StateError('Broken'));

          await expectLater(request, _throwsServerException(LocalizationKeys.unknownError));
        });
      });
    }
  });
}
