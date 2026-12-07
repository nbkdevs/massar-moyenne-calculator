import 'package:flutter/material.dart';
import 'package:massar_moyenne/massar_moyenne.dart';

import '../i18n.dart';
import 'widgets.dart';

class CodeScreen extends StatefulWidget {
  const CodeScreen({super.key, required this.l});
  final L l;
  @override
  State<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends State<CodeScreen> {
  final code = TextEditingController();
  static const notes = {
    'has_spaces': ['حُذفت المسافات', 'espaces retirés'],
    'has_domain': ['حُذف @taalim.ma', '@taalim.ma retiré'],
    'lowercase': ['حُوّلت الحروف إلى كبيرة', 'mis en majuscules'],
    'first_not_letter': ['يجب أن يبدأ بحرف', 'doit commencer par une lettre'],
    'wrong_length': ['يجب أن يتكون من 10 رموز', 'doit faire 10 caractères'],
    'non_digit': ['بعد الحرف أرقام فقط', 'chiffres seulement après la lettre'],
  };

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final v = code.text;
    final r = v.trim().isEmpty ? null : checkMassarCode(v);
    final cs = Theme.of(context).colorScheme;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(l.t('تحقق من شكل رمز التلميذ', 'Vérifier le format du code élève'), style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Text(l.t('حرف واحد متبوع بـ 9 أرقام، مثل G123456789. الأداة تتحقق من الشكل فقط ولا تتصل بأي خادم. لا تكتب كلمة السر أبدًا.',
          'Une lettre suivie de 9 chiffres, par exemple G123456789. Vérifie le format seulement, sans connexion. Ne tapez jamais de mot de passe.')),
      const SizedBox(height: 12),
      TextField(
        key: const Key('code'),
        controller: code,
        autocorrect: false,
        enableSuggestions: false,
        textDirection: TextDirection.ltr,
        decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'G123456789'),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 12),
      if (r != null)
        Card(
          color: r.valid ? cs.primaryContainer : cs.errorContainer,
          child: ListTile(
            leading: Icon(r.valid ? Icons.check_circle : Icons.error_outline),
            title: Text('${r.valid ? l.t('الشكل صحيح', 'Format correct') : l.t('الشكل غير صحيح', 'Format incorrect')}: ${r.normalized}',
                key: const Key('codeResult')),
            subtitle: r.problems.isEmpty ? null : Text(r.problems.map((p) => notes[p]![l.ar ? 0 : 1]).join(' · ')),
          ),
        ),
      Unofficial(l: l),
    ]);
  }
}
