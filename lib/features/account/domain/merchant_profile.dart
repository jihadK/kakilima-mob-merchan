/// Profil pedagang dari E04 `/me` (nama pemilik, nomor, lapak).
class MerchantProfile {
  const MerchantProfile({
    required this.name,
    required this.phoneLabel,
    required this.businessName,
    required this.categoryName,
    required this.sellerTypeLabel,
    required this.verified,
    this.verificationLabel,
  });

  final String name;

  /// Nomor tampilan "0812-3456-7890".
  final String phoneLabel;
  final String businessName;
  final String categoryName;
  final String sellerTypeLabel;
  final bool verified;
  final String? verificationLabel;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    final first = parts.first;
    return (parts.length > 1
            ? first[0] + parts[1][0]
            : first.substring(0, first.length >= 2 ? 2 : 1))
        .toUpperCase();
  }
}
