/// Cost sections. Pure Dart, no Flutter imports.
class Section {
  final String key;
  final String en;
  final String bn;
  const Section(this.key, this.en, this.bn);
}

const List<Section> kSections = [
  Section('design', 'Design', 'ডিজাইন'),
  Section('plate', 'Plate', 'প্লেট'),
  Section('positive', 'Positive', 'পজিটিভ'),
  Section('paper', 'Paper', 'কাগজ'),
  Section('printing', 'Printing', 'প্রিন্টিং'),
  Section('lamination', 'Lamination', 'লেমিনেশন'),
  Section('diecut', 'Die Cutting', 'ডাই কাটিং'),
  Section('foil', 'Foil', 'ফয়েল'),
  Section('emboss', 'Emboss', 'এমবস'),
  Section('binding', 'Binding', 'বাইন্ডিং'),
  Section('cutting', 'General Cutting', 'জেনারেল কাটিং'),
  Section('others', 'Others', 'অন্যান্য'),
];

Section sectionByKey(String key) => kSections.firstWhere(
      (s) => s.key == key,
      orElse: () => kSections.last,
    );
