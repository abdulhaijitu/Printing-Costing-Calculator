import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled Bangla fonts load and cover Bengali glyphs', () async {
    for (final f in ['Regular', 'Bold']) {
      final data = await rootBundle.load('assets/fonts/NotoSansBengali-$f.ttf');
      final font = pw.Font.ttf(data);
      expect(font.fontName, contains('Bengali'));
      final doc = pw.Document();
      doc.addPage(pw.Page(
          build: (_) => pw.Text('প্রিন্টিং কস্টিং শিট ১২৩',
              style: pw.TextStyle(font: font))));
      expect((await doc.save()).length, greaterThan(1000));
    }
  });
}
