import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import '../features/account/data/profile_repository.dart';
import '../features/account/domain/merchant_profile.dart';

/// Nama & lapak untuk pesan WhatsApp Admin; kosong bila profil belum termuat.
({String name, String business}) adminMessageIdentity(WidgetRef ref) {
  final MerchantProfile? p = ref.read(merchantProfileProvider).value;
  return (name: p?.name ?? '-', business: p?.businessName ?? '-');
}

/// Lembar WhatsApp Admin dengan pesan terisi (SPEC-PLAN-02 Pola bersama).
/// Nomor dari E10 `support_whatsapp` (`kontak.wa_admin`).
Future<void> openAdminWhatsApp(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String message,
  String? lead,
}) {
  final phone = ref.read(klAppConfigProvider)?.app.supportWhatsapp;
  return showKlWhatsAppSheet(
    context,
    title: title,
    lead: lead,
    message: message,
    adminPhone: phone,
    openUrl: ref.read(klUrlOpenerProvider),
  );
}
