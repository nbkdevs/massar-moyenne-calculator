import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_info.dart';
import 'i18n.dart';
import 'screens/about.dart';
import 'screens/average.dart';
import 'screens/bac.dart';
import 'screens/calendar.dart';
import 'screens/code.dart';

void main() => runApp(const MoyenneApp());

class MoyenneApp extends StatefulWidget {
  const MoyenneApp({super.key, this.initialArabic = true, this.today});
  final bool initialArabic;
  final DateTime? today;
  @override
  State<MoyenneApp> createState() => _MoyenneAppState();
}

class _MoyenneAppState extends State<MoyenneApp> {
  late bool ar = widget.initialArabic;
  int tab = 0;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      final v = p.getBool('arabic');
      if (v != null && mounted) setState(() => ar = v);
    }).catchError((_) {});
  }

  void _toggle() {
    setState(() => ar = !ar);
    SharedPreferences.getInstance().then((p) => p.setBool('arabic', ar)).catchError((_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final l = L(ar);
    const seed = Color(0xFF0F7A5C);
    final pages = [AverageScreen(l: l), BacScreen(l: l), CodeScreen(l: l), CalendarScreen(l: l, today: widget.today), AboutScreen(l: l)];
    return MaterialApp(
      title: AppInfo.name,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: seed, useMaterial3: true, fontFamilyFallback: const ['NotoSansArabic']),
      darkTheme: ThemeData(colorSchemeSeed: seed, useMaterial3: true, brightness: Brightness.dark, fontFamilyFallback: const ['NotoSansArabic']),
      builder: (c, child) => Directionality(textDirection: l.dir, child: child!),
      home: Builder(builder: (context) {
        return Scaffold(
          appBar: AppBar(
            title: Text(l.t(AppInfo.nameAr, AppInfo.name)),
            actions: [
              TextButton(key: const Key('lang'), onPressed: _toggle, child: Text(ar ? 'FR' : 'ع')),
            ],
          ),
          body: SafeArea(child: IndexedStack(index: tab, children: pages)),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: [
              NavigationDestination(icon: const Icon(Icons.calculate_outlined), label: l.t('المعدل', 'Moyenne')),
              NavigationDestination(icon: const Icon(Icons.school_outlined), label: l.t('الباك', 'Bac')),
              NavigationDestination(icon: const Icon(Icons.badge_outlined), label: l.t('الرمز', 'Code')),
              NavigationDestination(icon: const Icon(Icons.event_outlined), label: l.t('العطل', 'Vacances')),
              NavigationDestination(icon: const Icon(Icons.info_outline), label: l.t('حول', 'À propos')),
            ],
          ),
        );
      }),
    );
  }
}
