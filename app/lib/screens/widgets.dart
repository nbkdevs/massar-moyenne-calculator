import 'package:flutter/material.dart';
import 'package:massar_moyenne/massar_moyenne.dart';

import '../i18n.dart';

num? parse(String s) => num.tryParse(s.trim().replaceAll(',', '.'));
bool okGrade(num? v) => v != null && v >= 0 && v <= 20;

String mentionText(L l, num avg) {
  final m = mention(avg);
  return l.t(m.ar, m.fr);
}

class GradeField extends StatelessWidget {
  const GradeField({super.key, required this.controller, required this.label, this.onChanged});
  final TextEditingController controller;
  final String label;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label, hintText: '0 – 20', border: const OutlineInputBorder()),
          onChanged: onChanged,
        ),
      );
}

class ResultCard extends StatelessWidget {
  const ResultCard({super.key, required this.title, required this.value, this.subtitle, this.color});
  final String title;
  final String value;
  final String? subtitle;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Card(
      color: cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: t.titleSmall),
          Directionality(
              textDirection: TextDirection.ltr,
              child: Text(value, key: const Key('result'), style: t.headlineMedium?.copyWith(color: color ?? cs.primary, fontWeight: FontWeight.bold))),
          if (subtitle != null) Text(subtitle!, style: t.bodyMedium),
        ]),
      ),
    );
  }
}

class Unofficial extends StatelessWidget {
  const Unofficial({super.key, required this.l});
  final L l;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          l.t('أداة غير رسمية ولا تتبع وزارة التربية الوطنية. كل الحسابات تتم على هاتفك.',
              "Outil non officiel, sans lien avec le ministère de l'Éducation nationale. Tout est calculé sur votre téléphone."),
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      );
}
