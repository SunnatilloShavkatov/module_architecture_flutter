import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('BaseUpdateListener broadcasts updates and remembers the last type', () async {
    final listener = BaseUpdateListener();
    addTearDown(listener.updateListenerStream.close);
    final received = <(BaseListenerTypes, Object?)>[];
    listener.updateListenerStream.stream.listen((data) => received.add((data.type, data.object)));
    expect(listener.lastType, isNull);

    listener
      ..sinkUpdateListener<int>(type: BaseListenerTypes.progressUpdate, object: 40)
      ..sinkUpdateListener<int>();
    await pumpEventQueue();

    expect(received, [(BaseListenerTypes.progressUpdate, 40), (BaseListenerTypes.initial, null)]);
    expect(listener.lastType, BaseListenerTypes.initial);
  });
}
