import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:elifbauygulamasi/models/bitisik.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/Log.dart';
import '../models/game.dart';
import '../models/harf.dart';
import '../models/harfharake.dart';
import '../models/letter.dart';
import '../models/user.dart';

/// Uygulamanın yerel SQLite veritabanı ile tüm etkileşimini yönetir.
/// Singleton pattern: tüm uygulama boyunca tek bir `Database` örneği kullanılır.
class DbHelper {
  static final DbHelper dbProvider = DbHelper();
  Database? _db;

  Future<Database> get db async {
    _db ??= await initializeDb();
    return _db!;
  }

  Future<Database> initializeDb() async {
    final dbPath = join(await getDatabasesPath(), 'elif.db');
    return openDatabase(dbPath, version: 1, onCreate: _createDb);
  }

  Future<void> _createDb(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT, lastname TEXT, phone TEXT, address TEXT,
        username TEXT, password TEXT, email TEXT,
        isadmin INTEGER DEFAULT 0,
        isVerified INTEGER DEFAULT 0,
        hesapAcik INTEGER DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE letters(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT, annotation TEXT, image_path BLOB, music_path BLOB
      )
    ''');
    await db.execute('''
      CREATE TABLE harflersekil(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        harfname TEXT, harfannotation TEXT, harfimage_path BLOB, harfmusic_path BLOB
      )
    ''');
    await db.execute('''
      CREATE TABLE harflerharake(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        harfharakename TEXT, harfharakeannotation TEXT,
        harfharakeimage_path BLOB, harfharakemusic_path BLOB,
        harfTur INT
      )
    ''');
    await db.execute('''
      CREATE TABLE sureler(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sureadi TEXT, sureanlami TEXT, sureanlamiarapca TEXT,
        suremusic_path BLOB, hangisure INT
      )
    ''');
    await db.execute('''
      CREATE TABLE birlestirme(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        harfinadi TEXT, harfinaciklamasi TEXT,
        ses_path BLOB, image_path BLOB
      )
    ''');
    await db.execute('''
      CREATE TABLE game(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kullaniciId INTEGER, level TEXT,
        durum INTEGER DEFAULT 0,
        seviyeKilit INTEGER DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE log(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kullaniciId INTEGER,
        girisTarih TEXT, cikisTarih TEXT, kayitTarih TEXT,
        name TEXT, lastname TEXT, username TEXT,
        durum INTEGER DEFAULT 0,
        yapilanIslem TEXT, yapilanIslemders TEXT, yapilanIslemoyun TEXT,
        FOREIGN KEY (kullaniciId) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');
  }

  // ─── Şifre Güvenliği ─────────────────────────────────────────────────────

  /// Verilen şifreyi SHA-256 ile hash'ler.
  /// Düz metin şifre asla veritabanına yazılmaz.
  String hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  // ─── Log İşlemleri ───────────────────────────────────────────────────────

  Future<List<Log>> getLog() async {
    final database = await db;
    final result = await database.query('log');
    return result.map((e) => Log.fromObject(e)).toList();
  }

  Future<List<Log>> getLogusername(String kullaniciAdi) async {
    final database = await db;
    final result = await database.query(
      'log',
      where: 'username = ?',
      whereArgs: [kullaniciAdi],
    );
    return result.map((e) => Log.fromObject(e)).toList();
  }

  Future<int> insertLog(Log log) async {
    final database = await db;
    return database.insert('log', log.toMap());
  }

  Future<int> deleteLog(int id) async {
    final database = await db;
    return database.delete('log', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateLog(Log log) async {
    final database = await db;
    return database.update('log', log.toMap(), where: 'id = ?', whereArgs: [log.id]);
  }

  // ─── Game İşlemleri ──────────────────────────────────────────────────────

  Future<List<Game>> getGame() async {
    final database = await db;
    final result = await database.query('game');
    return result.map((e) => Game.fromObject(e)).toList();
  }

  Future<int> insertGame(Game game) async {
    final database = await db;
    return database.insert('game', game.toMap());
  }

  Future<int> deleteGame(int id) async {
    final database = await db;
    return database.delete('game', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateGame1(Game game, String level) async {
    final database = await db;
    return database.update(
      'game',
      game.toMap(),
      where: 'kullaniciId = ? AND level = ?',
      whereArgs: [game.kullaniciId, level],
    );
  }

  Future<Game?> queryGame(int userId) async {
    final database = await db;
    final games = await database.query(
      'game',
      where: 'kullaniciId = ?',
      whereArgs: [userId],
      limit: 1,
    );
    return games.isNotEmpty ? Game.fromMap(games.first) : null;
  }

  Future<bool> checkGameExists(int userId) async {
    return (await queryGame(userId)) != null;
  }

  Future<Game?> getGameById(int id) async {
    final database = await db;
    final result = await database.query('game', where: 'kullaniciId = ?', whereArgs: [id]);
    return result.isNotEmpty ? Game.fromObject(result.first) : null;
  }

  Future<int?> getGameStatusByUserIdAndLevel(int kullaniciId, String level) async {
    final database = await db;
    final result = await database.query(
      'game',
      where: 'kullaniciId = ? AND level = ?',
      whereArgs: [kullaniciId, level],
    );
    if (result.isEmpty) return null;
    return result.first['durum'] as int?;
  }

  /// `seviyeKilit` değerini döner; kilit varsa 0, açıksa 1.
  Future<int?> getGameStatusByUserIdAndLevelkilit(int kullaniciId, int level) async {
    final database = await db;
    final result = await database.query(
      'game',
      where: 'kullaniciId = ? AND level = ?',
      whereArgs: [kullaniciId.toString(), level.toString()],
    );
    if (result.isEmpty) return null;
    return result.first['seviyeKilit'] as int?;
  }

  // ─── Bitişik Harf İşlemleri ──────────────────────────────────────────────

  Future<List<BitisikHarfler>> getBitisikHarf() async {
    final database = await db;
    final result = await database.query('birlestirme');
    return result.map((e) => BitisikHarfler.fromObject(e)).toList();
  }

  Future<int> insertBitisikHarf(BitisikHarfler harf) async {
    final database = await db;
    return database.insert('birlestirme', harf.toMap());
  }

  Future<int> deleteBitisikHarf(int id) async {
    final database = await db;
    return database.delete('birlestirme', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateBitisikHarf(BitisikHarfler harf) async {
    final database = await db;
    return database.update('birlestirme', harf.toMap(), where: 'id = ?', whereArgs: [harf.id]);
  }

  // ─── Harf Hareke İşlemleri ───────────────────────────────────────────────

  Future<List<Harfharake>> getHarfharake() async {
    final database = await db;
    final result = await database.query('harflerharake');
    return result.map((e) => Harfharake.fromObject(e)).toList();
  }

  Future<int> insertHarfharake(Harfharake harf) async {
    final database = await db;
    return database.insert('harflerharake', harf.toMap());
  }

  Future<int> deleteHarfharake(int id) async {
    final database = await db;
    return database.delete('harflerharake', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateHarfharake(Harfharake harf) async {
    final database = await db;
    return database.update('harflerharake', harf.toMap(), where: 'id = ?', whereArgs: [harf.id]);
  }

  Future<List<Harfharake>> getharfustun() async {
    final database = await db;
    final result = await database.query('harflerharake', where: "harfTur = '1'");
    return result.map((e) => Harfharake.fromObject(e)).toList();
  }

  Future<List<Harfharake>> getharfesre() async {
    final database = await db;
    final result = await database.query('harflerharake', where: "harfTur = '2'");
    return result.map((e) => Harfharake.fromObject(e)).toList();
  }

  Future<List<Harfharake>> getharfotre() async {
    final database = await db;
    final result = await database.query('harflerharake', where: "harfTur = '3'");
    return result.map((e) => Harfharake.fromObject(e)).toList();
  }

  // ─── Harf (Şekil) İşlemleri ─────────────────────────────────────────────

  Future<List<Harf>> getHarf() async {
    final database = await db;
    final result = await database.query('harflersekil');
    return result.map((e) => Harf.fromObject(e)).toList();
  }

  Future<int> insertHarf(Harf harf) async {
    final database = await db;
    return database.insert('harflersekil', harf.toMap());
  }

  Future<int> deleteHarf(int id) async {
    final database = await db;
    return database.delete('harflersekil', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateHarf(Harf harf) async {
    final database = await db;
    return database.update('harflersekil', harf.toMap(), where: 'id = ?', whereArgs: [harf.id]);
  }

  // ─── Letter İşlemleri ────────────────────────────────────────────────────

  Future<List<Letter>> getLetters() async {
    final database = await db;
    final result = await database.query('letters');
    return result.map((e) => Letter.fromObject(e)).toList();
  }

  Future<int> insertLetter(Letter letter) async {
    final database = await db;
    return database.insert('letters', letter.toMap());
  }

  Future<int> deleteLetter(int id) async {
    final database = await db;
    return database.delete('letters', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateLetter(Letter letter) async {
    final database = await db;
    return database.update('letters', letter.toMap(), where: 'id = ?', whereArgs: [letter.id]);
  }

  // ─── Kullanıcı İşlemleri ─────────────────────────────────────────────────

  Future<List<User>> getUser(dynamic id) async {
    final database = await db;
    final result = await database.query('users');
    return result.map((e) => User.fromObject(e)).toList();
  }

  /// Yeni kullanıcı kaydeder. @elifba.com e-postası otomatik admin yapılır.
  Future<int> insert(User user) async {
    final int isAdmin = (user.email?.endsWith('@elifba.com') ?? false) ? 1 : 0;
    final int isVerified = isAdmin == 1 ? 1 : (user.isVerified ?? 0);
    final database = await db;
    return database.insert('users', {
      'username': user.username,
      'password': hashPassword(user.password!),
      'email': user.email,
      'name': user.name,
      'address': user.address,
      'lastname': user.lastname,
      'phone': user.phone,
      'isadmin': isAdmin,
      'isVerified': isVerified,
      'hesapAcik': 0,
    });
  }

  Future<int> delete(int id) async {
    final database = await db;
    return database.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> update(User user) async {
    final database = await db;
    return database.update(
      'users',
      {...user.toMap(), 'password': hashPassword(user.password!)},
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  /// Kullanıcının oturum durumunu `hesapAcik = 1` olarak günceller.
  Future<int> updateUserhesap(User user) async {
    final database = await db;
    return database.update(
      'users',
      {'hesapAcik': 1},
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> updateUser(User user) async {
    final database = await db;
    return database.update(
      'users',
      {
        'username': user.username,
        'email': user.email,
        'name': user.name,
        'address': user.address,
        'lastname': user.lastname,
        'phone': user.phone,
        'isadmin': 0,
        'isVerified': 1,
        'hesapAcik': 0,
      },
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> updateUserhesapById(int userId, int newValue) async {
    final database = await db;
    return database.update(
      'users',
      {'hesapAcik': newValue},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<User?> getUserById(int id) async {
    final database = await db;
    final result = await database.query('users', where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty ? User.fromObject(result.first) : null;
  }

  Future<User?> getUserByUsername(String username) async {
    final database = await db;
    final result = await database.query('users', where: 'username = ?', whereArgs: [username]);
    return result.isNotEmpty ? User.fromMap(result.first) : null;
  }

  Future<User?> getUserByEmail(String mail) async {
    final database = await db;
    final result = await database.query('users', where: 'email = ?', whereArgs: [mail]);
    return result.isNotEmpty ? User.fromObject(result.first) : null;
  }

  /// Log kaydında username ile arar; e-posta ile aramak isteniyorsa dikkat et.
  Future<User?> getUserByLogEmail(String kullaniciAdi) async {
    final database = await db;
    final result = await database.query('users', where: 'username = ?', whereArgs: [kullaniciAdi]);
    return result.isNotEmpty ? User.fromObject(result.first) : null;
  }

  Future<User?> getUserByPassword(String password, int id) async {
    final database = await db;
    final result = await database.query(
      'users',
      where: 'password = ?',
      whereArgs: [hashPassword(password)],
    );
    return result.isNotEmpty ? User.fromObject(result.first) : null;
  }

  /// `hesapAcik = 1` olan kullanıcıyı döner; otomatik giriş için kullanılır.
  Future<User?> autoLoginCompany() async {
    final database = await db;
    final result = await database.query(
      'users',
      where: 'hesapAcik = ?',
      whereArgs: [1],
      limit: 1,
    );
    if (result.isEmpty) return null;
    final user = User.fromObject(result.first);
    user.hesapAcik = 1;
    await database.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
    return user;
  }

  /// Kullanıcı adı ve şifreyle (hash karşılaştırmalı) giriş doğrular.
  Future<User?> checkUser(String username, String password) async {
    final database = await db;
    final result = await database.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, hashPassword(password)],
    );
    return result.isNotEmpty ? User.fromObject(result.first) : null;
  }

  /// Google ile giriş için düz metin şifre karşılaştırması yapar.
  Future<User?> checkUserGoogle(String username, String password) async {
    final database = await db;
    final result = await database.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return result.isNotEmpty ? User.fromObject(result.first) : null;
  }

  /// Aktif oturumu olan kullanıcıyı döner.
  Future<User?> getCurrentUser() async {
    final database = await db;
    final result = await database.query(
      'users',
      where: 'hesapAcik = ?',
      whereArgs: [1],
      limit: 1,
    );
    return result.isNotEmpty ? User.fromObject(result.first) : null;
  }

  Future<bool> mailkontrolet(String mail) async {
    final database = await db;
    final result = await database.query('users', where: 'email = ?', whereArgs: [mail]);
    return result.isNotEmpty;
  }

  Future<bool> kullaniciAdiKontrolEt(String kullaniciAdi) async {
    final database = await db;
    final result = await database.query('users', where: 'username = ?', whereArgs: [kullaniciAdi]);
    return result.isNotEmpty;
  }

  /// @elifba.com domainli tüm kullanıcıları admin yapar.
  Future<void> makeAdmin() async {
    final database = await db;
    await database.update(
      'users',
      {'isadmin': 1},
      where: 'email LIKE ?',
      whereArgs: ['%@elifba.com'],
    );
  }

  // ─── Log Giriş/Çıkış ─────────────────────────────────────────────────────

  Future<Log?> Loggiris(int userId) async {
    final database = await db;
    final result = await database.query(
      'log',
      where: 'kullaniciId = ?',
      whereArgs: [userId],
      limit: 1,
    );
    return result.isNotEmpty ? Log.fromMap(result.first) : null;
  }

  Future<bool> checklog(int userId) async {
    return (await Loggiris(userId)) != null;
  }

  /// Kullanıcıyı ve ilgili tüm log kayıtlarını siler, ardından VACUUM çalıştırır.
  Future<int> deleteUserLog(int id) async {
    final database = await db;
    await database.execute('DELETE FROM users WHERE id = $id;');
    await database.execute('DELETE FROM log WHERE kullaniciId = $id;');
    return database.rawUpdate('VACUUM');
  }
}
