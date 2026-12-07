// Renders real app screens to PNG for the store listings.
// Run from app/: flutter test screenshots/screenshots_test.dart  (writes ../store-graphics/raw/*.png)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:massar_moyenne_app/main.dart';

Future<void> _font(String family, List<String> files) async {
  final l = FontLoader(family);
  for (final f in files) {
    l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await l.load();
}

const _root = Key('root');

void main() {
  final out = Directory('../store-graphics/raw')..createSync(recursive: true);
  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/sdk/flutter';
  final fonts = '$flutterRoot/bin/cache/artifacts/material_fonts';

  setUpAll(() async {
    await _font('Roboto', ['$fonts/Roboto-Regular.ttf', '$fonts/Roboto-Medium.ttf', '$fonts/Roboto-Bold.ttf']);
    await _font('NotoSansArabic', ['/usr/share/fonts/truetype/sand-box/google/Noto Sans Arabic/NotoSansArabic-VariableFont_wdth,wght.ttf']);
    await _font('MaterialIcons', ['$fonts/MaterialIcons-Regular.otf']);
  });

  Future<void> shoot(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    final rb = tester.renderObject<RenderRepaintBoundary>(find.byKey(_root));
    final bytes = await tester.runAsync(() async {
      final img = await rb.toImage(pixelRatio: tester.view.devicePixelRatio);
      return img.toByteData(format: ui.ImageByteFormat.png);
    });
    File('${out.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  }

  Future<void> fill(WidgetTester t) async {
    const g = ['14', '12,5', '9', '16'], c = ['7', '5', '3', '2'];
    for (var i = 0; i < 4; i++) {
      await t.enterText(find.byKey(Key('g$i')), g[i]);
      await t.enterText(find.byKey(Key('c$i')), c[i]);
    }
    FocusManager.instance.primaryFocus?.unfocus();
  }

  for (final size in [const Size(1080, 1920), const Size(800, 1280)]) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}';
    testWidgets('screens $tag', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = size.width == 1080 ? 2.625 : 2.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(RepaintBoundary(key: _root, child: MoyenneApp(today: DateTime(2026, 12, 7))));
      await fill(tester);
      await shoot(tester, '1-average-$tag');

      await tester.tap(find.byIcon(Icons.school_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('regional')), '13.5');
      await tester.enterText(find.byKey(const Key('continuous')), '15');
      await tester.enterText(find.byKey(const Key('national')), '11');
      await tester.enterText(find.byKey(const Key('target')), '12');
      FocusManager.instance.primaryFocus?.unfocus();
      await shoot(tester, '2-bac-$tag');

      await tester.tap(find.byIcon(Icons.badge_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('code')), ' g123456789 ');
      FocusManager.instance.primaryFocus?.unfocus();
      await shoot(tester, '3-code-$tag');

      await tester.tap(find.byIcon(Icons.event_outlined));
      await shoot(tester, '4-calendar-$tag');

      await tester.tap(find.byKey(const Key('lang')));
      await tester.tap(find.byIcon(Icons.calculate_outlined));
      await shoot(tester, '5-french-$tag');
    });
  }
}
