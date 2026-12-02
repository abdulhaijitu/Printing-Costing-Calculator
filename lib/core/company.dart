/// Company details printed on the quote (Pro feature).
class CompanyProfile {
  final String name;
  final String address;
  final String phone;
  final String? logoBase64; // small PNG/JPG, stored in SQLite

  const CompanyProfile({
    this.name = '',
    this.address = '',
    this.phone = '',
    this.logoBase64,
  });

  bool get isEmpty =>
      name.isEmpty && address.isEmpty && phone.isEmpty && logoBase64 == null;

  Map<String, dynamic> toJson() => {
        'name': name,
        'address': address,
        'phone': phone,
        'logo': logoBase64,
      };

  factory CompanyProfile.fromJson(Map<String, dynamic> j) => CompanyProfile(
        name: j['name'] as String? ?? '',
        address: j['address'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
        logoBase64: j['logo'] as String?,
      );
}
