import 'package:flutter/material.dart';
import 'package:massar_moyenne/massar_moyenne.dart';

import '../i18n.dart';
import 'widgets.dart';

class BacScreen extends StatefulWidget {
  const BacScreen({super.key, required this.l});
  final L l;
  @override
  State<BacScreen> createState() => _BacScreenState();
}

class _BacScreenState extends State<BacScreen> {
  final n = TextEditingController(), r = TextEditingController(), c = TextEditingController(), target = TextEditingController(text: '10');

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final nv = parse(n.text), rv = parse(r.text), cv = parse(c.text), tv = parse(target.text);
    final hasRC = okGrade(rv) && okGrade(cv);
    final bac = hasRC && okGrade(nv) ? bacAverage(nv!, rv!, cv!) : null;
    final need = hasRC && okGrade(tv) ? requiredNational(tv, rv!, cv!) : null;
    String needText() {
      if (need == null) return l.t('أدخل نقطة الجهوي والمراقبة المستمرة', 'Saisissez le régional et le contrôle continu');
      switch (need.status) {
        case Status.secured:
          return l.t('هدفك مضمون بنقط الجهوي والمراقبة المستمرة', 'Objectif déjà assuré par le régional et le contrôle continu');
        case Status.impossible:
          return l.t('غير ممكن بهذه النقط', 'Impossible avec ces notes');
        case Status.reachable:
          return l.t('الحد الأدنى المطلوب في الامتحان الوطني', 'Minimum requis à l’examen national');
      }
    }

    void upd(String _) => setState(() {});
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.t('المعدل = 50% الوطني + 25% الجهوي + 25% المراقبة المستمرة', 'Moyenne = 50 % national + 25 % régional + 25 % contrôle continu'),
          style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 12),
      GradeField(key: const Key('regional'), controller: r, label: l.t('الامتحان الجهوي (الأولى باك)', 'Examen régional (1re bac)'), onChanged: upd),
      GradeField(key: const Key('continuous'), controller: c, label: l.t('المراقبة المستمرة (الثانية باك)', 'Contrôle continu (2e bac)'), onChanged: upd),
      GradeField(key: const Key('national'), controller: n, label: l.t('الامتحان الوطني', 'Examen national'), onChanged: upd),
      ResultCard(
          title: l.t('معدل الباكالوريا', 'Moyenne du bac'),
          value: bac == null ? '–' : '${bac.toStringAsFixed(2)} / 20',
          subtitle: bac == null ? null : '${l.t('الميزة', 'Mention')}: ${mentionText(l, bac)}'),
      const SizedBox(height: 16),
      GradeField(key: const Key('target'), controller: target, label: l.t('المعدل المستهدف', 'Moyenne visée'), onChanged: upd),
      ResultCard(
        title: needText(),
        value: need == null || need.status == Status.secured ? '✓' : '${need.value.toStringAsFixed(2)} / 20',
        color: need != null && need.status == Status.impossible ? Theme.of(context).colorScheme.error : null,
      ),
      Unofficial(l: l),
    ]);
  }
}
