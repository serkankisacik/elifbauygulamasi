import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'dbHelper.dart';
import '../models/letter.dart';
import '../models/harf.dart';
import '../models/harfharake.dart';
import '../models/bitisik.dart';

Future<String> _copyAsset(String assetPath, Directory docsDir) async {
  final relative = assetPath.replaceFirst('assets/', '');
  final parts = relative.split('/');
  final filename = parts.last;
  final subdir = parts.sublist(0, parts.length - 1).join('/');

  final targetDir = Directory('${docsDir.path}/elifba_assets/$subdir');
  await targetDir.create(recursive: true);

  final targetFile = File('${targetDir.path}/$filename');
  if (!targetFile.existsSync()) {
    final data = await rootBundle.load(assetPath);
    await targetFile.writeAsBytes(data.buffer.asUint8List());
  }
  return targetFile.path;
}

Future<void> seedDatabaseIfEmpty(DbHelper db) async {
  final existing = await db.getLetters();
  if (existing.isNotEmpty) return;

  final docs = await getApplicationDocumentsDirectory();

  // ── 1. Harfler (letters tablosu) ──────────────────────────────────────────
  final letters = [
    ['Elif',      'أ',  'assets/elifba/elif.png',     'assets/elifba/ses/elif.mp3'],
    ['Be',        'بَ', 'assets/elifba/be.png',       'assets/elifba/ses/be.mp3'],
    ['Te',        'تَ', 'assets/elifba/te.png',       'assets/elifba/ses/te.mp3'],
    ['Peltek Se', 'ثَ', 'assets/elifba/peltekSe.png', 'assets/elifba/ses/se.mp3'],
    ['Cim',       'جِ', 'assets/elifba/cim.png',      'assets/elifba/ses/cim.mp3'],
    ['Ha',        'حَ', 'assets/elifba/ha.png',       'assets/elifba/ses/ha.mp3'],
    ['Hı',        'خَ', 'assets/elifba/ğhı.png',      'assets/elifba/ses/hı.mp3'],
    ['Dal',       'دَ', 'assets/elifba/dal.png',      'assets/elifba/ses/dal.mp3'],
    ['Zel',       'ذَ', 'assets/elifba/zel.png',      'assets/elifba/ses/zel.mp3'],
    ['Ra',        'رَ', 'assets/elifba/ra.png',       'assets/elifba/ses/ra.mp3'],
    ['Ze',        'زَ', 'assets/elifba/ze.png',       'assets/elifba/ses/ze.mp3'],
    ['Sin',       'سِ', 'assets/elifba/sin.png',      'assets/elifba/ses/sin.mp3'],
    ['Şin',       'شِ', 'assets/elifba/şin.png',      'assets/elifba/ses/şin.mp3'],
    ['Sad',       'صَ', 'assets/elifba/sad.png',      'assets/elifba/ses/sad.mp3'],
    ['Dad',       'ضَ', 'assets/elifba/dad.png',      'assets/elifba/ses/dad.mp3'],
    ['Ta',        'طَ', 'assets/elifba/ta.png',       'assets/elifba/ses/tı.mp3'],
    ['Za',        'ظَ', 'assets/elifba/za.png',       'assets/elifba/ses/zı.mp3'],
    ['Ayın',      'عَ', 'assets/elifba/ayın.png',     'assets/elifba/ses/ayın.mp3'],
    ['Ğayn',      'غَ', 'assets/elifba/ğayn.png',     'assets/elifba/ses/gayın.mp3'],
    ['Fe',        'فَ', 'assets/elifba/fe.png',       'assets/elifba/ses/fe.mp3'],
    ['Kaf',       'قَ', 'assets/elifba/gaf.png',      'assets/elifba/ses/gaf.mp3'],
    ['Kef',       'كَ', 'assets/elifba/kef.png',      'assets/elifba/ses/kef.mp3'],
    ['Lam',       'لَ', 'assets/elifba/lam.png',      'assets/elifba/ses/lam.mp3'],
    ['Lam-Elif',  'لا', 'assets/elifba/lamelif.jpg',  'assets/elifba/ses/lamelif.mp3'],
    ['Mim',       'مِ', 'assets/elifba/mim.png',      'assets/elifba/ses/mim.mp3'],
    ['Nun',       'نُ', 'assets/elifba/nun.png',      'assets/elifba/ses/nun.mp3'],
    ['Vav',       'وَ', 'assets/elifba/vav.png',      'assets/elifba/ses/vav.mp3'],
    ['He',        'هَ', 'assets/elifba/he.png',       'assets/elifba/ses/he.mp3'],
    ['Ye',        'يَ', 'assets/elifba/ye.png',       'assets/elifba/ses/ye.mp3'],
  ];

  for (final row in letters) {
    final img = await _copyAsset(row[2], docs);
    final snd = await _copyAsset(row[3], docs);
    await db.insertLetter(Letter(name: row[0], annotation: row[1], imagePath: img, musicPath: snd));
  }

  // ── 2. Üstün hareke (harfTur = 1) ─────────────────────────────────────────
  final ustunData = [
    ['Elif Üstün',      'assets/elifba/ustun/elif_üstün.png',   'assets/elifba/ses/elif.mp3'],
    ['Be Üstün',        'assets/elifba/ustun/be_üstün.png',     'assets/elifba/ses/be.mp3'],
    ['Te Üstün',        'assets/elifba/ustun/te_üstün.png',     'assets/elifba/ses/te.mp3'],
    ['Se Üstün',        'assets/elifba/ustun/se_üstün.png',     'assets/elifba/ses/se.mp3'],
    ['Cim Üstün',       'assets/elifba/ustun/cim_üstün.png',    'assets/elifba/ses/cim.mp3'],
    ['Ha Üstün',        'assets/elifba/ustun/ha_üstün.png',     'assets/elifba/ses/ha.mp3'],
    ['Hı Üstün',        'assets/elifba/ustun/hı_üstün.png',     'assets/elifba/ses/hı.mp3'],
    ['Dal Üstün',       'assets/elifba/ustun/dal_üstün.png',    'assets/elifba/ses/dal.mp3'],
    ['Zel Üstün',       'assets/elifba/ustun/zel_üstün.png',    'assets/elifba/ses/zel.mp3'],
    ['Ra Üstün',        'assets/elifba/ustun/ra_üstün.png',     'assets/elifba/ses/ra.mp3'],
    ['Ze Üstün',        'assets/elifba/ustun/ze_üstün.png',     'assets/elifba/ses/ze.mp3'],
    ['Sin Üstün',       'assets/elifba/ustun/sin_üstün.png',    'assets/elifba/ses/sin.mp3'],
    ['Şin Üstün',       'assets/elifba/ustun/şin_üstün.png',    'assets/elifba/ses/şin.mp3'],
    ['Sad Üstün',       'assets/elifba/ustun/sad_üstün.png',    'assets/elifba/ses/sad.mp3'],
    ['Dad Üstün',       'assets/elifba/ustun/dad_üstün.png',    'assets/elifba/ses/dad.mp3'],
    ['Tı Üstün',        'assets/elifba/ustun/tı_üstün.png',     'assets/elifba/ses/tı.mp3'],
    ['Zı Üstün',        'assets/elifba/ustun/zı_üstün.png',     'assets/elifba/ses/zı.mp3'],
    ['Ayın Üstün',      'assets/elifba/ustun/ayın_üstün.png',   'assets/elifba/ses/ayın.mp3'],
    ['Gayın Üstün',     'assets/elifba/ustun/gayın_üstün.png',  'assets/elifba/ses/gayın.mp3'],
    ['Fe Üstün',        'assets/elifba/ustun/fe_üstün.png',     'assets/elifba/ses/fe.mp3'],
    ['Gaf Üstün',       'assets/elifba/ustun/gaf_üstün.png',    'assets/elifba/ses/gaf.mp3'],
    ['Kef Üstün',       'assets/elifba/ustun/kef_üstün.png',    'assets/elifba/ses/kef.mp3'],
    ['Lam Üstün',       'assets/elifba/ustun/lam_üstün.png',    'assets/elifba/ses/lam.mp3'],
    ['Mim Üstün',       'assets/elifba/ustun/mim_üstün.png',    'assets/elifba/ses/mim.mp3'],
    ['Nun Üstün',       'assets/elifba/ustun/nun_üstün.png',    'assets/elifba/ses/nun.mp3'],
    ['Vav Üstün',       'assets/elifba/ustun/vav_üstün.png',    'assets/elifba/ses/vav.mp3'],
    ['He Üstün',        'assets/elifba/ustun/he_üstün.png',     'assets/elifba/ses/he.mp3'],
    ['Ye Üstün',        'assets/elifba/ustun/ye_üstün.png',     'assets/elifba/ses/ye.mp3'],
  ];

  for (final row in ustunData) {
    final img = await _copyAsset(row[1], docs);
    final snd = await _copyAsset(row[2], docs);
    await db.insertHarfharake(Harfharake(
      harfharakename: row[0],
      harfharakeannotation: row[0],
      harfharakeimage_path: img,
      harfharakemusic_path: snd,
      harfTur: 1,
    ));
  }

  // ── 3. Esre hareke (harfTur = 2) ──────────────────────────────────────────
  final esreData = [
    ['Elif Esre',   'assets/elifba/esre/elif_esre.png',   'assets/elifba/ses/elif.mp3'],
    ['Be Esre',     'assets/elifba/esre/be_esre.png',     'assets/elifba/ses/be.mp3'],
    ['Te Esre',     'assets/elifba/esre/te_esre.png',     'assets/elifba/ses/te.mp3'],
    ['Se Esre',     'assets/elifba/esre/se_esre.png',     'assets/elifba/ses/se.mp3'],
    ['Cim Esre',    'assets/elifba/esre/cim_esre.png',    'assets/elifba/ses/cim.mp3'],
    ['Ha Esre',     'assets/elifba/esre/ha_esre.png',     'assets/elifba/ses/ha.mp3'],
    ['Hı Esre',     'assets/elifba/esre/hı_esre.png',     'assets/elifba/ses/hı.mp3'],
    ['Dal Esre',    'assets/elifba/esre/dal_esre.png',    'assets/elifba/ses/dal.mp3'],
    ['Zel Esre',    'assets/elifba/esre/zel_esre.png',    'assets/elifba/ses/zel.mp3'],
    ['Ra Esre',     'assets/elifba/esre/ra_esre.png',     'assets/elifba/ses/ra.mp3'],
    ['Ze Esre',     'assets/elifba/esre/ze_esre.png',     'assets/elifba/ses/ze.mp3'],
    ['Sin Esre',    'assets/elifba/esre/sin_esre.png',    'assets/elifba/ses/sin.mp3'],
    ['Şin Esre',    'assets/elifba/esre/şin_esre.png',    'assets/elifba/ses/şin.mp3'],
    ['Sad Esre',    'assets/elifba/esre/sad_esre.png',    'assets/elifba/ses/sad.mp3'],
    ['Dad Esre',    'assets/elifba/esre/dad_esre.png',    'assets/elifba/ses/dad.mp3'],
    ['Tı Esre',     'assets/elifba/esre/tı_esre.png',     'assets/elifba/ses/tı.mp3'],
    ['Zı Esre',     'assets/elifba/esre/zı_esre.png',     'assets/elifba/ses/zı.mp3'],
    ['Ayın Esre',   'assets/elifba/esre/ayın_esre.png',   'assets/elifba/ses/ayın.mp3'],
    ['Gayın Esre',  'assets/elifba/esre/gayın_esre.png',  'assets/elifba/ses/gayın.mp3'],
    ['Fe Esre',     'assets/elifba/esre/fe_esre.png',     'assets/elifba/ses/fe.mp3'],
    ['Gaf Esre',    'assets/elifba/esre/gaf_esre.png',    'assets/elifba/ses/gaf.mp3'],
    ['Kef Esre',    'assets/elifba/esre/kef_esre.png',    'assets/elifba/ses/kef.mp3'],
    ['Lam Esre',    'assets/elifba/esre/lam_esre.png',    'assets/elifba/ses/lam.mp3'],
    ['Mim Esre',    'assets/elifba/esre/mim_esre.png',    'assets/elifba/ses/mim.mp3'],
    ['Nun Esre',    'assets/elifba/esre/nun_esre.png',    'assets/elifba/ses/nun.mp3'],
    ['Vav Esre',    'assets/elifba/esre/vav_esre.png',    'assets/elifba/ses/vav.mp3'],
    ['He Esre',     'assets/elifba/esre/he_esre.png',     'assets/elifba/ses/he.mp3'],
    ['Ye Esre',     'assets/elifba/esre/ye_esre.png',     'assets/elifba/ses/ye.mp3'],
  ];

  for (final row in esreData) {
    final img = await _copyAsset(row[1], docs);
    final snd = await _copyAsset(row[2], docs);
    await db.insertHarfharake(Harfharake(
      harfharakename: row[0],
      harfharakeannotation: row[0],
      harfharakeimage_path: img,
      harfharakemusic_path: snd,
      harfTur: 2,
    ));
  }

  // ── 4. Ötre hareke (harfTur = 3) ──────────────────────────────────────────
  final otreData = [
    ['Elif Ötre',   'assets/elifba/otre/elif_ötre.png',   'assets/elifba/ses/elif.mp3'],
    ['Be Ötre',     'assets/elifba/otre/be_ötre.png',     'assets/elifba/ses/be.mp3'],
    ['Te Ötre',     'assets/elifba/otre/te_ötre.png',     'assets/elifba/ses/te.mp3'],
    ['Se Ötre',     'assets/elifba/otre/se_ötre.png',     'assets/elifba/ses/se.mp3'],
    ['Cim Ötre',    'assets/elifba/otre/cim_ötre.png',    'assets/elifba/ses/cim.mp3'],
    ['Ha Ötre',     'assets/elifba/otre/ha_ötre.png',     'assets/elifba/ses/ha.mp3'],
    ['Hı Ötre',     'assets/elifba/otre/hı_ötre.png',     'assets/elifba/ses/hı.mp3'],
    ['Dal Ötre',    'assets/elifba/otre/dal_ötre.png',    'assets/elifba/ses/dal.mp3'],
    ['Zel Ötre',    'assets/elifba/otre/zel_ötre.png',    'assets/elifba/ses/zel.mp3'],
    ['Ra Ötre',     'assets/elifba/otre/ra_ötre.png',     'assets/elifba/ses/ra.mp3'],
    ['Ze Ötre',     'assets/elifba/otre/ze_ötre.png',     'assets/elifba/ses/ze.mp3'],
    ['Sin Ötre',    'assets/elifba/otre/sin_ötre.png',    'assets/elifba/ses/sin.mp3'],
    ['Şin Ötre',    'assets/elifba/otre/şin_ötre.png',    'assets/elifba/ses/şin.mp3'],
    ['Sad Ötre',    'assets/elifba/otre/sad_ötre.png',    'assets/elifba/ses/sad.mp3'],
    ['Dad Ötre',    'assets/elifba/otre/dad_ötre.png',    'assets/elifba/ses/dad.mp3'],
    ['Tı Ötre',     'assets/elifba/otre/tı_ötre.png',     'assets/elifba/ses/tı.mp3'],
    ['Zı Ötre',     'assets/elifba/otre/zı_ötre.png',     'assets/elifba/ses/zı.mp3'],
    ['Ayın Ötre',   'assets/elifba/otre/ayın_ötre.png',   'assets/elifba/ses/ayın.mp3'],
    ['Gayın Ötre',  'assets/elifba/otre/gayın_ötre.png',  'assets/elifba/ses/gayın.mp3'],
    ['Fe Ötre',     'assets/elifba/otre/fe_ötre.png',     'assets/elifba/ses/fe.mp3'],
    ['Gaf Ötre',    'assets/elifba/otre/gaf_ötre.png',    'assets/elifba/ses/gaf.mp3'],
    ['Kef Ötre',    'assets/elifba/otre/kef_ötre.png',    'assets/elifba/ses/kef.mp3'],
    ['Lam Ötre',    'assets/elifba/otre/lam_ötre.png',    'assets/elifba/ses/lam.mp3'],
    ['Mim Ötre',    'assets/elifba/otre/mim_ötre.png',    'assets/elifba/ses/mim.mp3'],
    ['Nun Ötre',    'assets/elifba/otre/nun_ötre.png',    'assets/elifba/ses/nun.mp3'],
    ['Vav Ötre',    'assets/elifba/otre/vav_ötre.png',    'assets/elifba/ses/vav.mp3'],
    ['He Ötre',     'assets/elifba/otre/he_ötre.png',     'assets/elifba/ses/he.mp3'],
    ['Ye Ötre',     'assets/elifba/otre/ye_ötre.png',     'assets/elifba/ses/ye.mp3'],
  ];

  for (final row in otreData) {
    final img = await _copyAsset(row[1], docs);
    final snd = await _copyAsset(row[2], docs);
    await db.insertHarfharake(Harfharake(
      harfharakename: row[0],
      harfharakeannotation: row[0],
      harfharakeimage_path: img,
      harfharakemusic_path: snd,
      harfTur: 3,
    ));
  }

  // ── 5. Harfyazılış (harflersekil) ─────────────────────────────────────────
  final img = await _copyAsset('assets/harfyazi/ELİF.png', docs);
  final snd = await _copyAsset('assets/elifba/ses/elif.mp3', docs);
  await db.insertHarf(Harf(
    harfname: 'Elif',
    harfannotation: 'Elif yazılışı',
    harfimagePath: img,
    harfmusicPath: snd,
  ));

  // ── 6. Bitişik harfler (birlestirme) ──────────────────────────────────────
  final bitisikData = [
    'alime', 'bedee', 'beude', 'ebede', 'ecele', 'emera', 'ehade', 'ekele',
    'emine', 'erine', 'eseri', 'ezine', 'feale', 'fehüve', 'hamide', 'kelime',
    'ketebe', 'kütibe', 'meleke', 'meliki', 'mesedi', 'mesele', 'meselü',
    'nüfiha', 'rüsülü', 'samedü', 'sekete', 'selime', 'sülüsü', 'tebia',
    'vehüve', 'velede', 'verime', 'verise', 'vücide', 'zükira', 'üzine',
    'şeribe', 'şehide',
  ];

  for (final name in bitisikData) {
    final img = await _copyAsset('assets/elifba/bitisik/$name.png', docs);
    await db.insertBitisikHarf(BitisikHarfler(
      harfinadi: name,
      harfinaciklamasi: name,
      image_path: img,
      ses_path: '',
    ));
  }
}
