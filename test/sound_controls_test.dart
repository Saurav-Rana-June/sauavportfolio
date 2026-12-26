import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saurav_portfolio/data/methods/app_method.dart';
import 'package:saurav_portfolio/data/utils/ui_sound/ui_sound.dart';
import 'package:saurav_portfolio/widgets/layout/sound_controls.dart';

void main() {
  testWidgets('Floating button switches sound off and on again', (
    tester,
  ) async {
    // GetStorage needs a documents folder; an unavailable one is enough here,
    // since only its in-memory value is read back.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => '.dart_tool/test_storage',
    );
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(1440, 1024),
        builder: (_, __) => MaterialApp(
          home: const SizedBox(),
          builder: (_, child) => SoundControls(child: child!),
        ),
      ),
    );
    expect(UiSound.enabled.value, isTrue);

    await tester.tap(find.byIcon(Icons.volume_up_rounded));
    await tester.pump();
    expect(UiSound.enabled.value, isFalse);
    expect(AppMethod.getSoundEnabled(), isFalse);

    await tester.tap(find.byIcon(Icons.volume_off_rounded));
    await tester.pump();
    expect(UiSound.enabled.value, isTrue);
    expect(AppMethod.getSoundEnabled(), isTrue);
    await tester.pump(const Duration(seconds: 1));
  });
}
