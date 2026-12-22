import 'dart:io';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockChecker extends Mock implements InternetConnectionChecker;

void main() {
  group('NetworkInfoImpl', () {
    late _MockChecker checker;

    setUp(() => checker = _MockChecker());

    for (final connected in const [true, false]) {
      test('isConnected is $connected when the checker says so', () async {
        when(() => checker.hasConnection).thenAnswer((_) async => connected);

        expect(await NetworkInfoImpl(checker).isConnected, connected);
      });
    }

    test('is equal to another instance with the same checker', () {
      expect(NetworkInfoImpl(checker), NetworkInfoImpl(checker));
      expect(NetworkInfoImpl(checker).hashCode, NetworkInfoImpl(checker).hashCode);
      expect(NetworkInfoImpl(checker), isNot(NetworkInfoImpl(_MockChecker())));
    });
  });

  group('InternetConnectionChecker', () {
    late ServerSocket server;
    late AddressCheckOptions reachable;
    late AddressCheckOptions unreachable;

    setUp(() async {
      server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      reachable = AddressCheckOptions(address: InternetAddress.loopbackIPv4, port: server.port);
      // A port that was just released refuses connections.
      final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      unreachable = AddressCheckOptions(address: InternetAddress.loopbackIPv4, port: closed.port);
      await closed.close();
    });

    tearDown(() => server.close());

    InternetConnectionChecker createChecker(List<AddressCheckOptions> addresses) =>
        InternetConnectionChecker.createInstance(addresses: addresses, checkInterval: const Duration(minutes: 1));

    test('is online when at least one address is reachable', () async {
      final checker = createChecker([unreachable, reachable]);

      expect(await checker.hasConnection, isTrue);
      expect(await checker.connectionStatus, InternetConnectionStatus.connected);
    });

    test('is offline when no address is reachable', () async {
      final checker = createChecker([unreachable]);

      expect(await checker.hasConnection, isFalse);
      expect(await checker.connectionStatus, InternetConnectionStatus.disconnected);
    });

    test('is offline when there is nothing to check', () async {
      expect(await createChecker([]).hasConnection, isFalse);
    });

    test('reuses the last result until the addresses change', () async {
      final checker = createChecker([reachable]);
      expect(await checker.hasConnection, isTrue);

      await server.close();
      expect(await checker.hasConnection, isTrue);

      checker.addresses = [unreachable];
      expect(await checker.hasConnection, isFalse);
    });

    test('isHostReachable reports the checked address', () async {
      final checker = createChecker([]);

      expect(await checker.isHostReachable(reachable), AddressCheckResult(reachable, isSuccess: true));
      expect(await checker.isHostReachable(unreachable), AddressCheckResult(unreachable, isSuccess: false));
    });

    test('uses the default addresses with the given timeout', () {
      final checker = InternetConnectionChecker.createInstance(checkTimeout: const Duration(seconds: 1));

      expect(checker.addresses, const [
        AddressCheckOptions(hostname: 'one.one.one.one', timeout: Duration(seconds: 1)),
        AddressCheckOptions(hostname: 'dns.google', timeout: Duration(seconds: 1)),
      ]);
    });

    test('the default constructor returns one shared instance', () {
      expect(InternetConnectionChecker(), same(InternetConnectionChecker()));
    });
  });

  test('AddressCheckOptions rejects an address together with a hostname', () {
    expect(
      () => AddressCheckOptions(address: InternetAddress.loopbackIPv4, hostname: 'localhost'),
      throwsAssertionError,
    );
  });
}
