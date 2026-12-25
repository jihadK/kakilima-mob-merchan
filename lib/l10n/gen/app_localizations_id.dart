// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'KAKI LIMA Pedagang';

  @override
  String get welcomeTitle => 'Jualan jadi gampang';

  @override
  String get welcomeSubtitle =>
      'Pembeli di sekitar bisa melihat lapak Anda. Pesanan masuk langsung ke HP ini.';

  @override
  String get welcomeStart => 'Masuk';

  @override
  String get comingSoon => 'Segera hadir';

  @override
  String devApiInfo(String url) {
    return 'Mode dev · API: $url';
  }
}
