/// Free vs Pro rules. Pure Dart (no Flutter), unit-testable.
const int kFreeEstimateLimit = 10;

bool isProActive(DateTime? proUntil, DateTime now) =>
    proUntil != null && now.isBefore(proUntil);

/// Editing an existing estimate is always allowed; only new ones are limited.
bool canSaveNewEstimate({required int savedCount, required bool isPro}) =>
    isPro || savedCount < kFreeEstimateLimit;

DateTime proExpiryFrom(DateTime start) =>
    DateTime(start.year + 1, start.month, start.day);
