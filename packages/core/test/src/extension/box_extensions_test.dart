import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BoxX.listenable', () {
    late Box<dynamic> box;
    late int notified;

    void listener() => notified++;

    setUp(() async {
      notified = 0;
      box = await Hive.openBox<dynamic>('box_extensions_test', bytes: Uint8List(0));
    });

    tearDown(() => box.close());

    test('exposes the box as its value', () {
      expect(box.listenable().value, same(box));
    });

    test('notifies on every change', () async {
      box.listenable().addListener(listener);

      await box.put('a', 1);
      await box.delete('a');
      await pumpEventQueue();

      expect(notified, 2);
    });

    test('notifies only for the given keys', () async {
      box.listenable(keys: ['a']).addListener(listener);

      await box.put('b', 1);
      await pumpEventQueue();
      expect(notified, 0);

      await box.put('a', 1);
      await pumpEventQueue();
      expect(notified, 1);
    });

    test('stops notifying a removed listener', () async {
      final listenable = box.listenable()
        ..addListener(listener)
        ..removeListener(listener);

      await box.put('a', 1);
      await pumpEventQueue();
      expect(notified, 0);

      listenable.addListener(listener);
      await box.put('a', 2);
      await pumpEventQueue();
      expect(notified, 1);
    });
  });
}
