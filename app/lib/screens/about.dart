import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_info.dart';
import '../i18n.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.l});
  final L l;

  Future<void> _open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return ListView(padding: const EdgeInsets.all(20), children: [
      Center(
          child: CircleAvatar(
              radius: 40, backgroundColor: cs.primaryContainer, child: Icon(Icons.calculate, size: 44, color: cs.onPrimaryContainer))),
      const SizedBox(height: 12),
      Center(child: Text(l.t(AppInfo.nameAr, AppInfo.name), style: t.headlineSmall, textAlign: TextAlign.center)),
      Center(child: Text('${l.t('الإصدار', 'Version')} ${AppInfo.version}', style: t.bodySmall)),
      const SizedBox(height: 16),
      Text(
          l.t('احسب معدل المواد بالمعاملات، ومعدل الباكالوريا، والنقطة التي تحتاجها في الامتحان الوطني، وتحقق من شكل رمز التلميذ، وتابع العطل المدرسية. كل شيء يتم على هاتفك ولا يُرسل أي شيء.',
              'Calculez la moyenne avec coefficients, la moyenne du bac et la note nécessaire au national, vérifiez le format du code élève et suivez les vacances scolaires. Tout reste sur votre téléphone.'),
          style: t.bodyLarge),
      const SizedBox(height: 16),
      Card(
        color: cs.tertiaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text(l.t(
              'تطبيق غير رسمي ولا يتبع وزارة التربية الوطنية. لا يطلب كلمة السر ولا يتصل بمنصة الوزارة. لتسجيل الدخول استعمل فقط الروابط الرسمية التي تنتهي بـ men.gov.ma.',
              "Application non officielle, sans lien avec le ministère de l'Éducation nationale. Elle ne demande aucun mot de passe et ne se connecte à aucune plateforme du ministère. Pour vous connecter, utilisez uniquement les liens officiels en men.gov.ma.")),
        ),
      ),
      const SizedBox(height: 16),
      Text(l.t('أدلة أولياء الأمور والتلاميذ (تسجيل الدخول، النتائج، العطل):', 'Guides pour parents et élèves (connexion, résultats, vacances) :'),
          style: t.titleSmall),
      TextButton(
        key: const Key('siteLink'),
        style: TextButton.styleFrom(alignment: AlignmentDirectional.centerStart),
        onPressed: () => _open(AppInfo.siteUrl),
        child: const Text(AppInfo.siteUrl, style: TextStyle(decoration: TextDecoration.underline, fontSize: 16)),
      ),
      const Divider(),
      ListTile(leading: const Icon(Icons.privacy_tip_outlined), title: Text(l.t('سياسة الخصوصية', 'Confidentialité')), onTap: () => _open(AppInfo.privacyUrl)),
      ListTile(
          leading: const Icon(Icons.code),
          title: Text(l.t('الشفرة المصدرية (MIT)', 'Code source (MIT)')),
          subtitle: const Text(AppInfo.sourceUrl),
          onTap: () => _open(AppInfo.sourceUrl)),
    ]);
  }
}
