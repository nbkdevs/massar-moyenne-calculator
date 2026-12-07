import 'package:massar_moyenne/massar_moyenne.dart';

void main() {
  final bac = bacAverage(11, 13.5, 15);
  print('Bac average: $bac (${mention(bac).fr})');
  final r = requiredNational(12, 16, 17);
  print('National exam needed for 12/20: ${r.value} (${r.status.name})');
  print('Code check: ${checkMassarCode(' g123456789 ').normalized}');
}
