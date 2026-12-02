import 'package:flutter_test/flutter_test.dart';
import 'package:printing_costing_calculator/core/company.dart';
import 'package:printing_costing_calculator/core/entitlement.dart';

void main() {
  test('free users can save up to the limit, not beyond', () {
    expect(canSaveNewEstimate(savedCount: 9, isPro: false), isTrue);
    expect(canSaveNewEstimate(savedCount: 10, isPro: false), isFalse);
    expect(canSaveNewEstimate(savedCount: 500, isPro: true), isTrue);
  });

  test('pro is active only before expiry', () {
    final now = DateTime(2026, 12, 2);
    expect(isProActive(null, now), isFalse);
    expect(isProActive(DateTime(2027, 12, 2), now), isTrue);
    expect(isProActive(DateTime(2026, 12, 2), now), isFalse);
    expect(isProActive(DateTime(2026, 1, 1), now), isFalse);
  });

  test('pro lasts one year', () {
    expect(proExpiryFrom(DateTime(2026, 12, 2)), DateTime(2027, 12, 2));
  });

  test('company profile round trip and emptiness', () {
    expect(const CompanyProfile().isEmpty, isTrue);
    final c = CompanyProfile.fromJson(const CompanyProfile(
            name: 'A', address: 'B', phone: '1', logoBase64: 'xx')
        .toJson());
    expect(c.name, 'A');
    expect(c.logoBase64, 'xx');
    expect(c.isEmpty, isFalse);
  });
}
