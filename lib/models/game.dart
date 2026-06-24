/// Kullanıcının oyun seviyesi ilerlemesini temsil eder.
/// SQLite `game` tablosuyla bire bir eşleşir.
class Game {
  int? id;
  String? level;
  int? durum;
  int? seviyeKilit;
  int? kullaniciId;

  Game({
    this.id,
    this.level,
    required this.durum,
    required this.seviyeKilit,
    required this.kullaniciId,
  });

  Game copyWith({
    int? id,
    String? level,
    int? durum,
    int? seviyeKilit,
    int? kullaniciId,
  }) {
    return Game(
      id: id ?? this.id,
      level: level ?? this.level,
      durum: durum ?? this.durum,
      seviyeKilit: seviyeKilit ?? this.seviyeKilit,
      kullaniciId: kullaniciId ?? this.kullaniciId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'level': level,
      'durum': durum,
      'seviyeKilit': seviyeKilit,
      'kullaniciId': kullaniciId,
    };
  }

  factory Game.fromMap(Map<String, dynamic> map) {
    return Game(
      id: map['id'] as int?,
      level: map['level'] as String?,
      durum: map['durum'] as int? ?? 0,
      seviyeKilit: map['seviyeKilit'] as int? ?? 0,
      kullaniciId: map['kullaniciId'] as int?,
    );
  }

  factory Game.fromObject(dynamic o) {
    return Game(
      id: o['id'] != null ? int.tryParse(o['id'].toString()) : null,
      level: o['level'] as String?,
      durum: o['durum'] as int? ?? 0,
      seviyeKilit: o['seviyeKilit'] as int? ?? 0,
      kullaniciId: o['kullaniciId'] as int?,
    );
  }
}
