# Amazon Appstore listing kit: Moyenne & Bac Calculator

Upload by hand in the Amazon Developer Console. One submission, all 11 marketplaces (amazon.com, .co.uk, .de, .it, .fr, .es, .co.jp, .ca, .com.br, .com.mx, .com.au). Not submitted.

## Files
- APK: `releases/moyenne-bac-calculator-1.0.0.apk`, signed with the upload key `CN=Waliye Massar, O=NBK Devs, C=MA` (keystore `~/keystores/massar-moyenne-upload.jks`, box only).
- AAB (other stores): `releases/moyenne-bac-calculator-1.0.0.aab`
- Icons: `store-graphics/app-icon-512.png`, `store-graphics/app-icon-114.png`
- Screenshots: `store-graphics/phone-1080x1920/*.png` (5) and `store-graphics/phone-800x1280/*.png`
- Feature graphic: `store-graphics/feature-graphic-1024x500.png`

## App details
- **Title:** Moyenne & Bac Calculator
- **Package:** com.nbkdevs.moyennebac. Version 1.0.0 (code 1). Min SDK 24, target 36.
- **Category:** Education (fallback: Productivity)
- **Language:** Arabic (default) and French in the app; listing in English, with French/Arabic copies below.
- **Developer website:** https://waliyemassar.com/
- **Privacy policy:** https://waliyemassar.com/privacy-policy/
- **Contact email:** nbkdevs@gmail.com
- **Content rating:** General audience. No ads, no in-app purchases, no account, no data collected.
- **Permissions:** none beyond the androidx dynamic-receiver signature permission. Works offline.

## Short description (max 80 characters)
Moroccan grade average, bac average 50/25/25 and the national-exam mark needed.

## Long description (no URLs in this field)
Moyenne & Bac Calculator is a simple, private grade calculator for Moroccan students and parents, in Arabic and French.

What it does
• Weighted average (moyenne) out of 20: enter each subject's grade and coefficient
• Mention shown instantly: Passable, Assez bien, Bien, Très bien
• Baccalaureate average: 50% national exam, 25% regional exam, 25% continuous assessment
• Mark needed: the minimum national-exam average for 10, 12 or any target, or whether it is already secured
• Student code format check: one letter followed by 9 digits, with spaces and lower case fixed
• School calendar 2026-2027: the current or next break and the national holidays

Private and offline
• No sign-in, no password, no ads, no tracking
• Nothing you type leaves your phone

This is an unofficial tool. It is not affiliated with the Ministry of National Education and does not connect to any school platform. Use the official ministry portals to see your real marks.

## Description (French)
Calculez votre moyenne avec coefficients, la moyenne du bac (50 % national, 25 % régional, 25 % contrôle continu) et la note minimale nécessaire à l'examen national. Mentions, vérification du format du code élève et calendrier des vacances 2026-2027. Hors ligne, sans compte ni publicité. Application non officielle, sans lien avec le ministère de l'Éducation nationale.

## Description (Arabic)
احسب معدلك بالمعاملات، ومعدل الباكالوريا (50% الوطني، 25% الجهوي، 25% المراقبة المستمرة)، والنقطة الدنيا المطلوبة في الامتحان الوطني. مع الميزة، والتحقق من شكل رمز التلميذ، وعطل الموسم الدراسي 2026-2027. يعمل دون إنترنت، بلا حساب ولا إعلانات. تطبيق غير رسمي ولا يتبع وزارة التربية الوطنية.

## Keywords
moyenne, calcul moyenne, bac maroc, grade calculator, moyenne générale, examen national, régional, contrôle continu, حساب المعدل, باكالوريا

## Testing notes for reviewers
No login needed. On the first tab enter 14 (coef 7), 12,5 (5), 9 (3), 16 (2): average 12.91 / 20, mention Assez bien. The Bac tab computes 50/25/25. The language button (FR / ع) switches Arabic and French. The About tab links to the developer website.
