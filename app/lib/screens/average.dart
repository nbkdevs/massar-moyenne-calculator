import 'package:flutter/material.dart';
import 'package:massar_moyenne/massar_moyenne.dart';

import '../i18n.dart';
import 'widgets.dart';

class _Row {
  final name = TextEditingController();
  final grade = TextEditingController();
  final coef = TextEditingController(text: '1');
}

class AverageScreen extends StatefulWidget {
  const AverageScreen({super.key, required this.l});
  final L l;
  @override
  State<AverageScreen> createState() => _AverageScreenState();
}

class _AverageScreenState extends State<AverageScreen> {
  final rows = <_Row>[];

  @override
  void initState() {
    super.initState();
    const coefs = [7, 5, 5, 4];
    for (var i = 0; i < 4; i++) {
      rows.add(_Row()..coef.text = '${coefs[i]}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final items = <Subject>[];
    var bad = false;
    for (final r in rows) {
      if (r.grade.text.trim().isEmpty) continue;
      final g = parse(r.grade.text), c = parse(r.coef.text.isEmpty ? '1' : r.coef.text);
      if (!okGrade(g) || c == null || c <= 0) {
        bad = true;
        continue;
      }
      items.add(Subject(g!, c));
    }
    final avg = items.isEmpty ? null : weightedAverage(items);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.t('أدخل نقطة كل مادة ومعاملها', 'Saisissez la note et le coefficient de chaque matière'),
          style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 12),
      for (var i = 0; i < rows.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [
            Expanded(
                flex: 4,
                child: TextField(
                    controller: rows[i].name,
                    decoration: InputDecoration(labelText: '${l.t('المادة', 'Matière')} ${i + 1}', border: const OutlineInputBorder(), isDense: true))),
            const SizedBox(width: 6),
            Expanded(
                flex: 3,
                child: TextField(
                    key: Key('g$i'),
                    controller: rows[i].grade,
                    onChanged: (_) => setState(() {}),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: l.t('النقطة', 'Note'), border: const OutlineInputBorder(), isDense: true))),
            const SizedBox(width: 6),
            Expanded(
                flex: 3,
                child: TextField(
                    key: Key('c$i'),
                    controller: rows[i].coef,
                    onChanged: (_) => setState(() {}),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: l.t('معامل', 'Coef.'), border: const OutlineInputBorder(), isDense: true))),
            IconButton(onPressed: rows.length > 1 ? () => setState(() => rows.removeAt(i)) : null, icon: const Icon(Icons.close)),
          ]),
        ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: FilledButton.tonalIcon(
            onPressed: () => setState(() => rows.add(_Row())), icon: const Icon(Icons.add), label: Text(l.t('إضافة مادة', 'Ajouter une matière'))),
      ),
      const SizedBox(height: 12),
      if (bad) Text(l.t('النقط بين 0 و20، والمعامل أكبر من 0', 'Notes entre 0 et 20, coefficient supérieur à 0'), style: TextStyle(color: Theme.of(context).colorScheme.error)),
      ResultCard(
        title: l.t('المعدل', 'Moyenne'),
        value: avg == null ? '–' : '${avg.toStringAsFixed(2)} / 20',
        subtitle: avg == null ? null : '${l.t('الميزة', 'Mention')}: ${mentionText(l, avg)}',
      ),
      Unofficial(l: l),
    ]);
  }
}
