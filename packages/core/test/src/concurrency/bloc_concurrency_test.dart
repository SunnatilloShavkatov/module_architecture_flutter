import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const window = Duration(milliseconds: 50);
  late StreamController<int> events;
  late List<int> handled;

  setUp(() {
    events = StreamController<int>();
    handled = [];
  });

  tearDown(() => events.close());

  Stream<int> handle(int event) {
    handled.add(event);
    return Stream.value(event);
  }

  void listen(Stream<int> stream) => addTearDown(stream.listen((_) {}).cancel);

  Future<void> passWindow() => Future<void>.delayed(window * 3);

  test('throttle handles the first event of a window and drops the rest', () async {
    listen(throttle<int>(duration: window)(events.stream, handle));

    events
      ..add(1)
      ..add(2)
      ..add(3);
    await passWindow();
    expect(handled, [1]);

    events.add(4);
    await passWindow();
    expect(handled, [1, 4]);
  });

  group('debounce', () {
    test('handles only the last event of a burst', () async {
      listen(debounce<int>(duration: window, isBlocClosed: () => false)(events.stream, handle));

      events
        ..add(1)
        ..add(2)
        ..add(3);
      await passWindow();

      expect(handled, [3]);
    });

    test('skips the event when the bloc was closed in the meantime', () async {
      listen(debounce<int>(duration: window, isBlocClosed: () => true)(events.stream, handle));

      events.add(1);
      await passWindow();

      expect(handled, isEmpty);
    });
  });

  group('droppable', () {
    test('drops events while the current one is running', () async {
      final running = StreamController<int>();
      final emitted = <int>[];
      final subscription = droppable<int>()(events.stream, (event) {
        handled.add(event);
        return event == 1 ? running.stream : Stream.value(event);
      }).listen(emitted.add);
      addTearDown(subscription.cancel);

      events
        ..add(1)
        ..add(2);
      await pumpEventQueue();
      running.add(10);
      await running.close();
      await pumpEventQueue();
      events.add(3);
      await pumpEventQueue();

      expect(handled, [1, 3]);
      expect(emitted, [10, 3]);
    });

    test('forwards errors and keeps handling later events', () async {
      final errors = <Object>[];
      final subscription = droppable<int>()(
        events.stream,
        (event) => event == 1 ? Stream.error(StateError('failed')) : handle(event),
      ).listen((_) {}, onError: errors.add);
      addTearDown(subscription.cancel);

      events.add(1);
      await pumpEventQueue();
      events.add(2);
      await pumpEventQueue();

      expect(errors.single, isA<StateError>());
      expect(handled, [2]);
    });
  });
}
