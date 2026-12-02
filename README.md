# Printing Costing Calculator (প্রিন্টিং কস্টিং ক্যালকুলেটর)

Flutter app (Android/iOS), Bangla + English, offline (SQLite), PDF quote sharing.

## First-time setup
Platform folders (android/, ios/) are not included. Generate them in this folder:

```powershell
flutter create . --org com.yourname --project-name printing_costing_calculator
flutter pub get
flutter test
flutter run
```

Do NOT let `flutter create` overwrite `lib/` or `pubspec.yaml` — it keeps existing files.
On Android, if `sqflite`/`printing` complain, set `minSdkVersion 21` or higher in `android/app/build.gradle`.

## Structure
- `lib/core/` — pure Dart calculation engine (no Flutter): `calculator.dart`, `rates.dart`, `models.dart`, `sections.dart`
- `test/calculator_test.dart` — unit tests for the formulas
- `lib/data/db.dart` — SQLite storage (estimates, rates, language)
- `lib/ui/` — Home, New/Edit estimate, cost item sheet (with auto calculators), Result/Quote, History, Rates
- `lib/pdf/quote_pdf.dart` — PDF quote + share (Bangla font via Google Fonts, needs internet the first time)

## Formulas (default rate card)
- Total = sum of line items; Profit = Total × %; Price = Total + Profit; Per unit = Price ÷ Qty
- Plate = rate × plates
- Printing = max(min charge × plates, per-1000 rate × plates × qty ÷ 1000)
- Lamination = width × height × rate × qty
- Paper = rate × units × (1 + wastage%)

Edit rates in the **Rates** tab. Verify the formulas against your real jobs (Phase 1) and adjust.

## Play Store checklist
Signed AAB, privacy policy page (app stores all data locally; PDF font is fetched from Google Fonts), data safety form, 12 testers × 14 days closed testing.
