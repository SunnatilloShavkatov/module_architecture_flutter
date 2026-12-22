import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('SizeX', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('tells phones from tablets on mobile platforms', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

      expect(const Size(375, 812).isMobile, isTrue);
      expect(const Size(375, 812).isTablet, isFalse);
      expect(const Size(768, 1024).isMobile, isFalse);
      expect(const Size(768, 1024).isTablet, isTrue);
    });

    test('is neither a phone nor a tablet on other platforms', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;

      expect(const Size(375, 812).isMobile, isFalse);
      expect(const Size(768, 1024).isTablet, isFalse);
    });

    test('isSmallDevice depends on the height', () {
      expect(const Size(375, 740).isSmallDevice, isTrue);
      expect(const Size(375, 741).isSmallDevice, isFalse);
    });
  });

  testWidgets('SizeExtension reads the values from MediaQuery', (tester) async {
    const data = MediaQueryData(
      size: Size(400, 800),
      devicePixelRatio: 2,
      padding: EdgeInsets.only(top: 20),
      viewInsets: EdgeInsets.only(bottom: 300),
      viewPadding: EdgeInsets.only(top: 24),
      textScaler: TextScaler.linear(1.5),
    );
    late BuildContext context;
    await tester.pumpWidget(
      MediaQuery(
        data: data,
        child: Builder(
          builder: (innerContext) {
            context = innerContext;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(context.kSize, data.size);
    expect(context.width, 400);
    expect(context.height, 800);
    expect(context.padding, data.padding);
    expect(context.viewInsets, data.viewInsets);
    expect(context.viewPadding, data.viewPadding);
    expect(context.devicePixelRatio, 2);
    expect(context.textScaler, data.textScaler);
  });
}
