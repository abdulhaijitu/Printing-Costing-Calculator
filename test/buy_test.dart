import 'package:flutter_test/flutter_test.dart';
import 'package:printing_costing_calculator/core/buy.dart';

void main() {
  test('buy URL carries device id and plan', () {
    final u = buyProUri('7K3F-Q9ZA');
    expect(u.toString(), 'https://pcc.ctweb.app/buy.php?device=7K3F-Q9ZA&plan=year');
  });

  test('activate link yields the key', () {
    expect(licenseKeyFromLink(Uri.parse('pcc://activate?key=PCC1-abc_-x')),
        'PCC1-abc_-x');
    expect(licenseKeyFromLink(Uri.parse('pcc://activate?key=PCC1-a%2Bb')),
        'PCC1-a+b');
  });

  test('other links are ignored', () {
    expect(licenseKeyFromLink(Uri.parse('pcc://activate')), isNull);
    expect(licenseKeyFromLink(Uri.parse('pcc://other?key=x')), isNull);
    expect(licenseKeyFromLink(Uri.parse('https://x.test/?key=x')), isNull);
  });
}
