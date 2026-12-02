import 'package:intl/intl.dart';

import '../core/sections.dart';

/// Minimal bilingual strings (Bangla default, English).
const Map<String, List<String>> _s = {
  'appTitle': ['Printing Costing', 'প্রিন্টিং কস্টিং'],
  'home': ['Home', 'হোম'],
  'history': ['History', 'হিস্ট্রি'],
  'rates': ['Rates', 'রেট'],
  'newEstimate': ['New Estimate', 'নতুন এস্টিমেট'],
  'editEstimate': ['Edit Estimate', 'এস্টিমেট এডিট'],
  'recent': ['Recent estimates', 'সাম্প্রতিক এস্টিমেট'],
  'empty': ['No estimates yet', 'এখনও কোনো এস্টিমেট নেই'],
  'customer': ['Customer', 'কাস্টমারের নাম'],
  'job': ['Job / product', 'কাজ / প্রোডাক্ট'],
  'quantity': ['Quantity (pcs)', 'পরিমাণ (পিস)'],
  'profit': ['Profit', 'লাভ'],
  'profitPct': ['%', '%'],
  'profitFixedAmt': ['Fixed ৳', 'ফিক্সড ৳'],
  'fixed': ['fixed', 'ফিক্সড'],
  'paperRates': ['Paper rates', 'কাগজের রেট'],
  'paperRatesHint': [
    'Save the papers you buy often; pick one when adding a paper cost.',
    'যে কাগজ প্রায়ই কেনেন সেগুলো সেভ রাখুন; কাগজের খরচ যোগ করার সময় বেছে নিলেই রেট বসে যাবে।'
  ],
  'addPaper': ['Add paper', 'কাগজ যোগ করুন'],
  'editPaper': ['Edit paper', 'কাগজ এডিট'],
  'paperName': ['Paper name (e.g. Art card 300gsm 23x36)', 'কাগজের নাম (যেমন আর্ট কার্ড 300gsm 23x36)'],
  'noPapers': ['No saved papers yet', 'এখনও কোনো কাগজ সেভ করা নেই'],
  'pickPaper': ['Saved paper', 'সেভ করা কাগজ'],
  'manualRate': ['Enter rate manually', 'রেট নিজে লিখুন'],
  'addItem': ['Add cost item', 'খরচ যোগ করুন'],
  'noItems': ['No cost items added', 'কোনো খরচ যোগ করা হয়নি'],
  'section': ['Section', 'সেকশন'],
  'note': ['Note (optional)', 'বিবরণ (ঐচ্ছিক)'],
  'amount': ['Amount (৳)', 'পরিমাণ (৳)'],
  'save': ['Save', 'সেভ'],
  'cancel': ['Cancel', 'বাতিল'],
  'delete': ['Delete', 'ডিলিট'],
  'calculate': ['Calculate', 'হিসাব করুন'],
  'useResult': ['Use this amount', 'এই পরিমাণ বসান'],
  'viewQuote': ['Calculate & view quote', 'হিসাব ও কোট দেখুন'],
  'totalCost': ['Total cost', 'মোট খরচ'],
  'profitAmt': ['Profit', 'লাভ'],
  'custPrice': ['Customer price', 'কাস্টমার মূল্য'],
  'perUnit': ['Per unit price', 'প্রতি পিস মূল্য'],
  'quote': ['Quote', 'কোট'],
  'costSheet': ['PRINTING COST SHEET', 'প্রিন্টিং কস্টিং শিট'],
  'sharePdf': ['Share PDF', 'PDF শেয়ার'],
  'edit': ['Edit', 'এডিট'],
  'date': ['Date', 'তারিখ'],
  'machine': ['Machine', 'মেশিন'],
  'plates': ['Number of plates', 'প্লেটের সংখ্যা'],
  'minCharge': ['Minimum charge', 'মিনিমাম চার্জ'],
  'perThousand': ['Per thousand', 'পার থাউজেন্ড'],
  'usedHigher': ['Higher of the two is used', 'যেটা বেশি সেটা ধরা হয়'],
  'lamType': ['Lamination type', 'লেমিনেশনের ধরন'],
  'glue': ['Glue', 'গ্লু'],
  'matte': ['Matte', 'ম্যাট'],
  'spotuv': ['Spot UV', 'স্পট ইউভি'],
  'width': ['Width (inch)', 'প্রস্থ (ইঞ্চি)'],
  'height': ['Height (inch)', 'উচ্চতা (ইঞ্চি)'],
  'paperUnit': ['Rate is per', 'রেট প্রতি'],
  'ream': ['Ream', 'রিম'],
  'sheet': ['Sheet', 'শীট'],
  'rate': ['Rate (৳)', 'রেট (৳)'],
  'units': ['Number of units', 'ইউনিট সংখ্যা'],
  'wastage': ['Wastage %', 'ওয়েস্টেজ %'],
  'autoCalc': ['Auto calculator', 'অটো ক্যালকুলেটর'],
  'invalid': ['Enter a valid number', 'সঠিক সংখ্যা দিন'],
  'required': ['Required', 'আবশ্যক'],
  'needItems': ['Add at least one cost item', 'কমপক্ষে একটি খরচ যোগ করুন'],
  'plateRates': ['Plate rate (per plate)', 'প্লেট রেট (প্রতি প্লেট)'],
  'printMinRates': ['Printing minimum (per plate)', 'প্রিন্টিং মিনিমাম (প্রতি প্লেট)'],
  'printKRates': ['Printing per 1000 impressions', 'প্রিন্টিং প্রতি হাজার'],
  'lamRates': ['Lamination (per sq inch)', 'লেমিনেশন (প্রতি বর্গইঞ্চি)'],
  'resetRates': ['Reset to defaults', 'ডিফল্টে ফিরুন'],
  'saved': ['Saved', 'সেভ হয়েছে'],
  'deleteQ': ['Delete this estimate?', 'এই এস্টিমেট ডিলিট করবেন?'],
  'language': ['Language', 'ভাষা'],
  'pro': ['Pro', 'প্রো'],
  'free': ['Free', 'ফ্রি'],
  'upgrade': ['Upgrade to Pro', 'প্রো-তে আপগ্রেড'],
  'company': ['Company', 'কোম্পানি'],
  'companyName': ['Company name', 'কোম্পানির নাম'],
  'address': ['Address', 'ঠিকানা'],
  'phone': ['Phone', 'ফোন'],
  'logo': ['Logo', 'লোগো'],
  'pickLogo': ['Choose logo', 'লোগো বাছুন'],
  'removeLogo': ['Remove logo', 'লোগো মুছুন'],
  'proOnly': [
    'Pro feature: upgrade to edit your company details',
    'প্রো ফিচার: কোম্পানির তথ্য দিতে আপগ্রেড করুন'
  ],
  'limitTitle': ['Free limit reached', 'ফ্রি সীমা শেষ'],
  'limitMsg': [
    'The free version saves up to 10 estimates. Upgrade to Pro or delete old ones.',
    'ফ্রি ভার্সনে সর্বোচ্চ ১০টি এস্টিমেট সেভ করা যায়। প্রো-তে আপগ্রেড করুন বা পুরনো এস্টিমেট ডিলিট করুন।'
  ],
  'savedCount': ['Saved estimates', 'সেভ করা এস্টিমেট'],
  'fCalc': ['All calculations', 'সব হিসাব'],
  'fHistory': ['Saved estimates', 'সেভ করা এস্টিমেট'],
  'unlimited': ['Unlimited', 'সীমাহীন'],
  'fWatermark': ['PDF without watermark', 'ওয়াটারমার্ক ছাড়া PDF'],
  'fCompany': ['Your company name & logo on quotes', 'কোটে নিজের কোম্পানির নাম ও লোগো'],
  'activateTitle': ['Activate Pro', 'প্রো চালু করুন'],
  'deviceId': ['Your Device ID', 'আপনার ডিভাইস আইডি'],
  'copyId': ['Copy', 'কপি'],
  'copied': ['Copied', 'কপি হয়েছে'],
  'howToGetKey': [
    'Your license key is tied to this Device ID and works only on this phone.',
    'লাইসেন্স কী এই ডিভাইস আইডির সাথে যুক্ত থাকে এবং শুধু এই ফোনেই কাজ করে।'
  ],
  'buyPro': ['Buy Pro — ৳500 / 1 year', 'প্রো কিনুন — ৳৫০০ / ১ বছর'],
  'buyProHint': [
    'Pay with bKash / Nagad in your browser. Your license key is shown right after payment; tap "Add to app" or paste it below.',
    'ব্রাউজারে bKash / Nagad দিয়ে পেমেন্ট করুন। পেমেন্টের পরই লাইসেন্স কী দেখানো হবে; "অ্যাপে বসান" ট্যাপ করুন বা নিচে পেস্ট করুন।'
  ],
  'orEnterKey': ['Already have a key?', 'আগেই কী পেয়েছেন?'],
  'openBrowserFailed': [
    'Could not open the browser. Visit pcc.ctweb.app/buy.php and enter your Device ID.',
    'ব্রাউজার খোলা গেল না। pcc.ctweb.app/buy.php-এ গিয়ে আপনার ডিভাইস আইডি দিন।'
  ],
  'updateAvailable': ['New version', 'নতুন ভার্সন'],
  'updateHint': [
    'Tap Update: the app downloads the new version and opens the installer. Your data and Pro license stay.',
    'আপডেট চাপলে অ্যাপ নতুন ভার্সন ডাউনলোড করে ইনস্টলার খুলবে। আপনার ডেটা ও প্রো লাইসেন্স থাকবে।'
  ],
  'later': ['Later', 'পরে'],
  'updateNow': ['Update', 'আপডেট করুন'],
  'downloading': ['Downloading update…', 'আপডেট ডাউনলোড হচ্ছে…'],
  'installOpenFailed': [
    'Could not open the installer. Allow "Install unknown apps" for this app and try again.',
    'ইনস্টলার খোলা গেল না। এই অ্যাপের জন্য "Install unknown apps" অনুমতি দিয়ে আবার চেষ্টা করুন।'
  ],
  'updateNetworkFailed': [
    'Download failed. Check your internet connection and try again.',
    'ডাউনলোড হয়নি। ইন্টারনেট সংযোগ দেখে আবার চেষ্টা করুন।'
  ],
  'updateChecksumFailed': [
    'The downloaded file was corrupted. Please try again.',
    'ডাউনলোড করা ফাইলটি নষ্ট হয়ে গেছে। আবার চেষ্টা করুন।'
  ],
  'checkUpdate': ['Check for update', 'আপডেট চেক করুন'],
  'upToDate': ['You have the latest version', 'আপনার কাছে সর্বশেষ ভার্সনই আছে'],
  'version': ['Version', 'ভার্সন'],
  'licenseKey': ['License key', 'লাইসেন্স কী'],
  'activate': ['Activate', 'চালু করুন'],
  'keyOk': ['Pro activated', 'প্রো চালু হয়েছে'],
  'keyMalformed': [
    'That does not look like a license key. Check for missing characters.',
    'এটা লাইসেন্স কী-র মতো দেখাচ্ছে না। কোনো অক্ষর বাদ পড়েছে কিনা দেখুন।'
  ],
  'keyBadSig': [
    'This key is not valid for this phone.',
    'এই কী এই ফোনের জন্য নয়।'
  ],
  'keyExpired': ['This key has expired on', 'এই কী-র মেয়াদ শেষ হয়েছে'],
  'testActivate': ['Activate Pro (test build only)', 'প্রো চালু করুন (শুধু টেস্ট বিল্ড)'],
  'proActive': ['Pro active until', 'প্রো সক্রিয়, মেয়াদ'],
  'pdfFontNote': [
    'PDF font could not be loaded (offline); Bangla text may not show.',
    'PDF ফন্ট লোড হয়নি (অফলাইন); বাংলা লেখা নাও দেখা যেতে পারে।'
  ],
};

class L10n {
  static bool bn = true;

  static String t(String key) {
    final v = _s[key];
    if (v == null) return key;
    return bn ? v[1] : v[0];
  }

  static String section(String key) {
    final s = sectionByKey(key);
    return bn ? s.bn : s.en;
  }

  static String digits(String s) {
    if (!bn) return s;
    const bnD = '০১২৩৪৫৬৭৮৯';
    final b = StringBuffer();
    for (final r in s.runes) {
      final c = String.fromCharCode(r);
      final i = '0123456789'.indexOf(c);
      b.write(i >= 0 ? bnD[i] : c);
    }
    return b.toString();
  }

  static String num(double v, {int maxDecimals = 2}) {
    final f = NumberFormat(
        maxDecimals > 0 ? '#,##0.${'#' * maxDecimals}' : '#,##0', 'en');
    return digits(f.format(v));
  }

  static String money(double v) => '৳ ${num(v)}';

  /// ASCII number for text fields: "20" not "20.0", "0.004" not "4.0E-3".
  static String plain(double v) {
    if (v == v.roundToDouble() && v.abs() < 1e15) return v.toInt().toString();
    var s = v.toStringAsFixed(4);
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    return s;
  }

  /// Per-unit prices under 1 show more decimals for accuracy.
  static String perUnit(double v) =>
      '৳ ${num(v, maxDecimals: v < 1 ? 4 : 2)}';

  static String date(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return digits('${two(d.day)}/${two(d.month)}/${d.year}');
  }
}
