/// Uygulamanın kullanıcı veri modelini temsil eder.
/// SQLite `users` tablosuyla bire bir eşleşir.
class User {
  int? id;
  String? username;
  String? name;
  String? lastname;
  String? phone;
  String? address;
  String? password;
  String? email;
  int? isadmin;
  int? isVerified;
  int? hesapAcik;

  User({
    this.id,
    this.username,
    this.password,
    this.email,
    this.name,
    this.address,
    this.lastname,
    this.phone,
    this.isadmin = 0,
    this.isVerified = 0,
    this.hesapAcik = 0,
  });

  User.withId(
    this.id,
    this.username,
    this.password,
    this.email,
    this.name,
    this.address,
    this.lastname,
    this.phone, {
    required int isadmin,
    required int isVerified,
    required int hesapAcik,
  })  : isadmin = isadmin,
        isVerified = isVerified,
        hesapAcik = hesapAcik;

  User copyWith({
    int? id,
    String? username,
    String? name,
    String? lastname,
    String? phone,
    String? address,
    String? password,
    String? email,
    int? isadmin,
    int? isVerified,
    int? hesapAcik,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      name: name ?? this.name,
      lastname: lastname ?? this.lastname,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      password: password ?? this.password,
      email: email ?? this.email,
      isadmin: isadmin ?? this.isadmin,
      isVerified: isVerified ?? this.isVerified,
      hesapAcik: hesapAcik ?? this.hesapAcik,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'name': name,
      'lastname': lastname,
      'phone': phone,
      'address': address,
      'password': password,
      'email': email,
      'isadmin': isadmin,
      'isVerified': isVerified,
      'hesapAcik': hesapAcik,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as int?,
      username: map['username'] as String?,
      name: map['name'] as String?,
      lastname: map['lastname'] as String?,
      phone: map['phone'] as String?,
      address: map['address'] as String?,
      password: map['password'] as String?,
      email: map['email'] as String?,
      isadmin: map['isadmin'] as int? ?? 0,
      isVerified: map['isVerified'] as int? ?? 0,
      hesapAcik: map['hesapAcik'] as int? ?? 0,
    );
  }

  factory User.fromObject(dynamic o) {
    return User(
      id: o['id'] != null ? int.tryParse(o['id'].toString()) : null,
      username: o['username'] as String?,
      name: o['name'] as String?,
      lastname: o['lastname'] as String?,
      phone: o['phone'] as String?,
      address: o['address'] as String?,
      password: o['password'] as String?,
      email: o['email'] as String?,
      isadmin: o['isadmin'] as int? ?? 0,
      isVerified: o['isVerified'] as int? ?? 0,
      hesapAcik: o['hesapAcik'] as int? ?? 0,
    );
  }
}
