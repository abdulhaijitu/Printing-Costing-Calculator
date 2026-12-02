/// Where customers buy Pro. The page takes the Device ID, runs the BD Pay
/// checkout, and shows the license key (plus a pcc://activate link) afterwards.
const String kBuyBaseUrl = 'https://pcc.ctweb.app/buy.php';

Uri buyProUri(String deviceId, {String plan = 'year'}) =>
    Uri.parse(kBuyBaseUrl).replace(queryParameters: {
      'device': deviceId,
      'plan': plan,
    });

/// Extracts the license key from a `pcc://activate?key=...` link, or null if
/// the link is not one of ours.
String? licenseKeyFromLink(Uri uri) {
  if (uri.scheme != 'pcc' || uri.host != 'activate') return null;
  final key = uri.queryParameters['key']?.trim();
  return (key == null || key.isEmpty) ? null : key;
}
