import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navigation/navigation.dart';
import 'package:system/src/presentation/internet_connection/internet_connection_page.dart';
import 'package:system/src/router/system_router.dart';

import '../../../test_helpers/pump_router.dart';

class _FakeInjector extends Fake implements Injector;

class _FakeConnectivity extends Fake implements Connectivity {
  final StreamController<List<ConnectivityResult>> _controller = StreamController.broadcast();

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged => _controller.stream;

  void emit(ConnectivityResult result) => _controller.add([result]);

  Future<void> close() => _controller.close();
}

class _FakeNetworkInfo extends Fake implements NetworkInfo {
  bool online = false;

  @override
  Future<bool> get isConnected async => online;
}

void main() {
  late _FakeConnectivity fakeConnectivity;
  late _FakeNetworkInfo fakeNetworkInfo;

  setUp(() {
    fakeConnectivity = _FakeConnectivity();
    fakeNetworkInfo = _FakeNetworkInfo();
    // The page reads both services from the global injector.
    AppInjector.instance
      ..registerSingleton<Connectivity>(fakeConnectivity)
      ..registerSingleton<NetworkInfo>(fakeNetworkInfo);
  });

  tearDown(() async {
    await AppInjector.instance.unregister<Connectivity>();
    await AppInjector.instance.unregister<NetworkInfo>();
    await fakeConnectivity.close();
  });

  Future<void> openPage(WidgetTester tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: Routes.initial, builder: (_, _) => const Text('previous page')),
        ...const SystemRouter().getRouters(_FakeInjector()),
      ],
    );
    await tester.pumpRouter(router);
    unawaited(router.pushNamed<void>(Routes.noInternet));
    await tester.pumpAndSettle();
    expect(find.byType(InternetConnectionPage), findsOneWidget);
  }

  Future<void> changeConnectivity(WidgetTester tester, ConnectivityResult result) async {
    fakeConnectivity.emit(result);
    await tester.pumpAndSettle();
  }

  Future<void> tapRetry(WidgetTester tester) async {
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    // Let the 1 second throttle window of the button finish.
    await tester.pump(const Duration(seconds: 1));
  }

  group('InternetConnectionPage', () {
    testWidgets('closes when the network comes back with internet access', (tester) async {
      await openPage(tester);

      fakeNetworkInfo.online = true;
      await changeConnectivity(tester, ConnectivityResult.wifi);

      expect(find.byType(InternetConnectionPage), findsNothing);
      expect(find.text('previous page'), findsOneWidget);
    });

    testWidgets('stays open when the network comes back without internet access', (tester) async {
      await openPage(tester);

      await changeConnectivity(tester, ConnectivityResult.wifi);

      expect(find.byType(InternetConnectionPage), findsOneWidget);
    });

    testWidgets('stays open when the device reports no network', (tester) async {
      await openPage(tester);

      fakeNetworkInfo.online = true;
      await changeConnectivity(tester, ConnectivityResult.none);

      expect(find.byType(InternetConnectionPage), findsOneWidget);
    });

    testWidgets('retry closes the page when there is internet access', (tester) async {
      await openPage(tester);

      fakeNetworkInfo.online = true;
      await tapRetry(tester);

      expect(find.byType(InternetConnectionPage), findsNothing);
      expect(find.text('previous page'), findsOneWidget);
    });

    testWidgets('retry keeps the page open while offline and can be used again', (tester) async {
      await openPage(tester);

      await tapRetry(tester);
      expect(find.byType(InternetConnectionPage), findsOneWidget);

      fakeNetworkInfo.online = true;
      await tapRetry(tester);
      expect(find.byType(InternetConnectionPage), findsNothing);
    });

    testWidgets('cannot be closed with the system back button', (tester) async {
      await openPage(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(InternetConnectionPage), findsOneWidget);
    });
  });
}
