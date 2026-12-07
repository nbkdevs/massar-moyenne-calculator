import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:massar_moyenne_app/main.dart';

void main() {
  testWidgets('weighted average and mention', (t) async {
    await t.pumpWidget(const MoyenneApp(initialArabic: false));
    await t.enterText(find.byKey(const Key('g0')), '14');
    await t.enterText(find.byKey(const Key('c0')), '7');
    await t.enterText(find.byKey(const Key('g1')), '12,5');
    await t.enterText(find.byKey(const Key('c1')), '5');
    await t.enterText(find.byKey(const Key('g2')), '9');
    await t.enterText(find.byKey(const Key('c2')), '3');
    await t.enterText(find.byKey(const Key('g3')), '16');
    await t.enterText(find.byKey(const Key('c3')), '2');
    await t.pump();
    expect(find.text('12.91 / 20'), findsOneWidget);
    expect(find.textContaining('Assez bien'), findsOneWidget);
  });

  testWidgets('bac and needed mark', (t) async {
    await t.pumpWidget(const MoyenneApp(initialArabic: false));
    await t.tap(find.text('Bac'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('regional')), '8.5');
    await t.enterText(find.byKey(const Key('continuous')), '12');
    await t.pump();
    expect(find.text('9.75 / 20'), findsOneWidget);
    await t.enterText(find.byKey(const Key('national')), '11');
    await t.pump();
    expect(find.text('10.63 / 20'), findsOneWidget);
  });

  testWidgets('code check, calendar, about, arabic', (t) async {
    await t.pumpWidget(MoyenneApp(initialArabic: false, today: DateTime(2026, 12, 7)));
    await t.tap(find.text('Code'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('code')), ' g123456789 ');
    await t.pump();
    expect(find.textContaining('G123456789'), findsWidgets);
    await t.tap(find.text('Vacances'));
    await t.pumpAndSettle();
    expect(find.textContaining('En cours'), findsOneWidget);
    await t.tap(find.text('À propos'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.byKey(const Key('siteLink')), 200, scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('siteLink')), findsOneWidget);
    await t.tap(find.byKey(const Key('lang')));
    await t.pumpAndSettle();
    expect(find.text('حاسبة المعدل والباكالوريا'), findsWidgets);
  });
}
