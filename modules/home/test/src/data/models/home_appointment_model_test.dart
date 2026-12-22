import 'package:flutter_test/flutter_test.dart';
import 'package:home/src/data/models/home_appointment_model.dart';
import 'package:home/src/domain/entities/home_appointment_entity.dart';

void main() {
  const tService = HomeAppointmentServiceModel(id: 5, name: 'Haircut', price: 25, durationMin: 30);
  const tBusiness = HomeAppointmentBusinessModel(id: 20, name: 'Test Barber', address: '123 Main St');
  const tStaff = HomeAppointmentStaffModel(id: 30, name: 'Test Staff');

  final tModel = HomeAppointmentModel(
    id: 1,
    userId: 10,
    businessId: 20,
    staffId: 30,
    services: const [tService],
    startTime: DateTime(2024, 6, 15, 10),
    endTime: DateTime(2024, 6, 15, 10, 30),
    status: 'CONFIRMED',
    totalPrice: 25,
    business: tBusiness,
    staff: tStaff,
  );

  group('HomeAppointmentModel', () {
    test('is a HomeAppointmentEntity', () => expect(tModel, isA<HomeAppointmentEntity>()));

    test('fromMap reads ids from the nested objects', () {
      final model = HomeAppointmentModel.fromMap(const {
        'id': 1,
        'user': {'id': 10},
        'business': {'id': 20, 'name': 'Test Barber', 'address': '123 Main St'},
        'staff': {'id': 30, 'fullName': 'Test Staff'},
        'services': [
          {'id': 5, 'name': 'Haircut', 'price': 25, 'durationMin': 30},
        ],
        'startTime': '2024-06-15T10:00:00.000',
        'endTime': '2024-06-15T10:30:00.000',
        'status': 'CONFIRMED',
        'totalPrice': 25,
      });

      expect(model, tModel);
    });

    test('fromMap falls back to defaults for missing fields', () {
      final model = HomeAppointmentModel.fromMap(const {});
      final epoch = DateTime.fromMillisecondsSinceEpoch(0);

      expect(
        model,
        HomeAppointmentModel(
          id: 0,
          userId: 0,
          businessId: 0,
          staffId: 0,
          services: const [],
          startTime: epoch,
          endTime: epoch,
          status: '',
          totalPrice: 0,
        ),
      );
      expect(model.business, isNull);
      expect(model.staff, isNull);
    });

    test('fromMap uses the epoch for dates that cannot be parsed', () {
      final model = HomeAppointmentModel.fromMap(const {'startTime': 'tomorrow', 'endTime': ''});

      expect(model.startTime, DateTime.fromMillisecondsSinceEpoch(0));
      expect(model.endTime, DateTime.fromMillisecondsSinceEpoch(0));
    });

    test('toMap writes flat ids and nested objects', () {
      expect(tModel.toMap(), {
        'id': 1,
        'userId': 10,
        'businessId': 20,
        'staffId': 30,
        'services': [
          {'id': 5, 'name': 'Haircut', 'price': 25.0, 'durationMin': 30},
        ],
        'startTime': '2024-06-15T10:00:00.000',
        'endTime': '2024-06-15T10:30:00.000',
        'status': 'CONFIRMED',
        'totalPrice': 25.0,
        'business': {'id': 20, 'name': 'Test Barber', 'address': '123 Main St'},
        'staff': {'id': 30, 'fullName': 'Test Staff'},
      });
    });

    test('toMap writes null for absent business and staff', () {
      final map = HomeAppointmentModel.fromMap(const {}).toMap();

      expect(map['business'], isNull);
      expect(map['staff'], isNull);
    });
  });

  group('HomeAppointmentServiceModel', () {
    test('round-trips through a map', () {
      expect(HomeAppointmentServiceModel.fromMap(tService.toMap()), tService);
    });

    test('fromMap falls back to defaults for missing fields', () {
      expect(
        HomeAppointmentServiceModel.fromMap(const {}),
        const HomeAppointmentServiceModel(id: 0, name: '', price: 0, durationMin: 0),
      );
    });
  });

  group('HomeAppointmentBusinessModel', () {
    test('round-trips through a map', () {
      expect(HomeAppointmentBusinessModel.fromMap(tBusiness.toMap()), tBusiness);
    });

    test('fromMap falls back to defaults for missing fields', () {
      expect(
        HomeAppointmentBusinessModel.fromMap(const {}),
        const HomeAppointmentBusinessModel(id: 0, name: '', address: ''),
      );
    });
  });

  group('HomeAppointmentStaffModel', () {
    test('round-trips through a map', () => expect(HomeAppointmentStaffModel.fromMap(tStaff.toMap()), tStaff));

    test('fromMap uses name when fullName is absent', () {
      expect(HomeAppointmentStaffModel.fromMap(const {'id': 30, 'name': 'Test Staff'}), tStaff);
    });

    test('fromMap falls back to defaults for missing fields', () {
      expect(HomeAppointmentStaffModel.fromMap(const {}), const HomeAppointmentStaffModel(id: 0, name: ''));
    });
  });
}
