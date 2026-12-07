import 'package:flutter/material.dart';
import 'package:massar_moyenne/massar_moyenne.dart';

import '../i18n.dart';
import 'widgets.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key, required this.l, this.today});
  final L l;
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final nb = nextBreak(today ?? DateTime.now());
    final cs = Theme.of(context).colorScheme;
    String range(CalendarEntry e) => e.start == e.end ? e.start : '${e.start} → ${e.end}';
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(
        color: cs.primaryContainer,
        child: ListTile(
          leading: const Icon(Icons.beach_access_outlined),
          title: Text(nb == null
              ? l.t('لا توجد عطل أخرى هذا الموسم', 'Plus de vacances cette année')
              : '${nb.current ? l.t('الآن', 'En cours') : l.t('القادمة', 'Prochaines')}: ${l.t(nb.entry.ar, nb.entry.fr)}'),
          subtitle: nb == null ? null : Text(range(nb.entry), textDirection: TextDirection.ltr),
        ),
      ),
      const SizedBox(height: 8),
      Text(l.t('العطل والأعياد الوطنية 2026-2027', 'Vacances et fêtes nationales 2026-2027'), style: Theme.of(context).textTheme.titleMedium),
      for (final e in calendar)
        ListTile(
          dense: true,
          tileColor: nb != null && nb.entry.key == e.key ? cs.secondaryContainer : null,
          leading: Icon(e.type == 'break' ? Icons.event_available : Icons.flag_outlined),
          title: Text(l.t(e.ar, e.fr), style: TextStyle(fontWeight: e.type == 'break' ? FontWeight.w600 : null)),
          trailing: Text(range(e), textDirection: TextDirection.ltr),
        ),
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
            l.t('الأعياد الدينية حسب رؤية الهلال: عيد الفطر حوالي 9–11 مارس 2027، عيد الأضحى حوالي 15–17 ماي 2027.',
                'Fêtes religieuses selon le croissant lunaire : Aïd al-Fitr vers le 9–11 mars 2027, Aïd al-Adha vers le 15–17 mai 2027.'),
            style: Theme.of(context).textTheme.bodySmall),
      ),
      Unofficial(l: l),
    ]);
  }
}
