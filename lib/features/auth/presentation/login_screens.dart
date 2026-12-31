import 'package:go_router/go_router.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../l10n/gen/app_localizations.dart';

/// H02 Masuk app Pedagang: 1 isian nomor HP, tombol besar (PR-01..05).
/// **UI saja**: E01/E02 belum disambungkan (token login menunggu KPT-119).
class MerchantLoginScreen extends StatelessWidget {
  const MerchantLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return KlPhoneLoginScreen(
      title: l10n.loginTitle,
      lead: l10n.loginLead,
      brandSubtitle: l10n.loginBrandSub,
      merchant: true,
      onSubmit: (phone) async {
        // TODO(KPT-119): E01 requestOtp(app: MERCHANT); 429 → KlPhoneSubmitError(blocking: true).
        context.push(AppRoutes.loginCode, extra: phone);
      },
    );
  }
}

/// H03 Kode OTP app Pedagang (UI saja).
class MerchantOtpScreen extends StatelessWidget {
  const MerchantOtpScreen({super.key, required this.phone});

  final KlPhone phone;

  @override
  Widget build(BuildContext context) {
    return KlOtpScreen(
      phone: phone,
      notice: KlLocalizations.of(context).loginNotConnected,
      onChangeNumber: () => context.pop(),
      // TODO(KPT-119): E02 verifyOtp → simpan token → H07 / H08 / H04 / H12.
      onCompleted: (_) {},
    );
  }
}
