import 'package:flutter/widgets.dart';

/// Arabic and French strings. The language is picked in the app bar and saved on the phone.
class L {
  final bool ar;
  const L(this.ar);
  String t(String a, String f) => ar ? a : f;
  TextDirection get dir => ar ? TextDirection.rtl : TextDirection.ltr;
}
