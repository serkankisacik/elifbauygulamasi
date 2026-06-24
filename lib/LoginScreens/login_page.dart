import 'package:elifbauygulamasi/data/dbHelper.dart';
import 'package:elifbauygulamasi/AdminScreens/admin.dart';
import 'package:elifbauygulamasi/LoginScreens/forgetpassword.dart';
import 'package:elifbauygulamasi/KullaniciScreens/home.dart';
import 'package:elifbauygulamasi/LoginScreens/register.dart';
import 'package:elifbauygulamasi/models/Log.dart';
import 'package:elifbauygulamasi/models/letter.dart';
import 'package:elifbauygulamasi/models/validation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../data/googlesign.dart';
import '../models/game.dart';
import '../models/user.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'googleregister.dart';

class LoginPage extends StatefulWidget {
  LoginPage(
      {Key? key, required this.user, required this.game, required this.log,})
      : super(key: key);
  User user;
  Game game;
  Log log;
  @override
  State<LoginPage> createState() => _LoginPageState();
}

//0xffa875ea
class _LoginPageState extends State<LoginPage> with ValidationMixin {
  var letter = Letter(name: "", annotation: "", imagePath: "", musicPath: "");
  var dbHelper = DbHelper();
  final _formKey = GlobalKey<FormState>();
  late String _password;
  late String _userName;
  late String email = "";
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  late String _errorMessage;
  GoogleSignInAccount? user;
  int deneme = 1;


  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: Color(0xffad80ea),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Container(
                      height: height * .20,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          fit: BoxFit.cover,
                          image: AssetImage("assets/images/topImage.png"),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 60,
                      left: 0,
                      child: logo(),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.only(top: 0),
                  child: Center(
                    child: Container(
                      width: 350,
                      height: 170,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage("assets/resim/Elif-Baa.png"),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        customSizedBox(),
                        buildUserNameField(),
                        buildPasswordField(),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Container(
                            child: TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          ForgetPasswordPage()),
                                ); // Şifremi unuttum butonuna tıklandığında yapılacak işlemler
                              },
                              child: Text(
                                "Şifremi Unuttum ?",
                                style: GoogleFonts.comicNeue(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        _LoginButton(),
                        _submitButton(),
                        buildcizgi(),
                        _googleButton(),
                        SizedBox(height: 10),
                        _guestButton(),
                        SizedBox(height: 10),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildUserNameField() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            "Kullanıcı Adı",
            style: GoogleFonts.comicNeue(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(
            height: 5,
          ),
          TextFormField(
              textCapitalization: TextCapitalization.sentences,
              controller: _usernameController,
              keyboardType: TextInputType.name,
              decoration: InputDecoration(
                  border: InputBorder.none, //kenarlıkları yok eder
                  filled: true),
              validator:
                  validateUserName, // form alanına ait formatın uygunluğu mesela isim için 2 karekter lazım gibi
              onSaved: (String? value) {
                _userName = value!;
              }),
        ],
      ),
    );
  }

  Widget buildPasswordField() {
    bool isPassword = true;
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            "Şifre",
            style: GoogleFonts.comicNeue(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(
            height: 5,
          ),
          TextFormField(
              controller: _passwordController,
              obscureText: isPassword,
              keyboardType: TextInputType.name,
              decoration: InputDecoration(
                border: InputBorder.none, //kenarlıkları yok eder
                filled: true,
              ),
              validator:
                  validatePasswordd, // form alanına ait formatın uygunluğu mesela isim için 2 karekter lazım gibi
              onSaved: (String? value) {
                _password = value!;
              }),
        ],
      ),
    );
  }

  Widget _submitButton() {
    return TextButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => RegisterPage()),
        );
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 55),
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.symmetric(vertical: 15),
        alignment: Alignment.center,
        decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(50)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                  color: Color(0xff9964d5),
                  offset: Offset(2, 4),
                  blurRadius: 5,
                  spreadRadius: 2)
            ],
            gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xff823ac6),
                  Color(0xff703dd0),
                ])),
        child: Text(
          "Kayıt Ol",
          style: GoogleFonts.comicNeue(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _LoginButton() {
    return TextButton(
      onPressed: () => girisYap(_usernameController.text, _passwordController.text),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 55),
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.symmetric(vertical: 15),
        alignment: Alignment.center,
        decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(50)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                  color: Color(0xff9964d5),
                  offset: Offset(2, 4),
                  blurRadius: 5,
                  spreadRadius: 2)
            ],
            gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xff823ac6),
                  Color(0xff703dd0),
                ])),
        child: Text(
          "Giriş Yap",
          style: GoogleFonts.comicNeue(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _googleButton() {
    return TextButton(
      onPressed: () async {
        signIn();
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 55),
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.symmetric(vertical: 15),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(50)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Color(0xffa06dd7),
              offset: Offset(2, 4),
              blurRadius: 5,
              spreadRadius: 2,
            ),
          ],
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Colors.white, Colors.white],
          ),
          image: DecorationImage(
            image: AssetImage("assets/images/google.png"),
            fit: BoxFit.contain, // resim boyutunu ayarlamak için fit özelliği
            alignment: Alignment.centerLeft,
          ),
        ),
        child: Center(
          child: Text(
            textAlign: TextAlign.end,
            'Google ile giriş yap ',
            style: GoogleFonts.comicNeue(
              color: Colors.black,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _guestButton() {
    return TextButton(
      onPressed: _misafirGirisYap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 55),
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.symmetric(vertical: 15),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(50)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black12,
              offset: Offset(2, 4),
              blurRadius: 5,
              spreadRadius: 2,
            ),
          ],
          border: Border.all(color: Colors.white54, width: 1.5),
          color: Colors.transparent,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_outline, color: Colors.white70, size: 20),
            SizedBox(width: 8),
            Text(
              'Misafir olarak devam et',
              style: GoogleFonts.comicNeue(
                color: Colors.white70,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _misafirGirisYap() {
    // Misafir kullanıcı: DB'ye kaydedilmez, id=-1 ile ayırt edilir.
    // Kayıt gerektiren özellikler (oyun ilerlemesi, log) bu id kontrolüyle devre dışı bırakılabilir.
    final misafirUser = User(
      id: -1,
      username: 'misafir',
      name: 'Misafir',
      lastname: '',
      email: '',
      isadmin: 0,
      isVerified: 1,
      hesapAcik: 0,
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => HomePage(
          user: misafirUser,
          letter: letter,
          name: misafirUser.name,
          username: misafirUser.username,
          email: misafirUser.email,
          lastname: misafirUser.lastname,
          game: widget.game,
        ),
      ),
    );
  }

  Widget logo() {
    return Container(
      margin: EdgeInsets.only(
        left: 300,
      ),
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/Diyanet.png'),
        ),
      ),
    );
  }

  void _showResendDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: Colors.lightBlueAccent,
            width: 2,
          ),
        ),
        child: Container(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Kullanıcı Bulunamadı",
                style: GoogleFonts.comicNeue(
                  color: Colors.lightBlueAccent,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 24),
              Divider(
                color: Colors.white,
                thickness: 2,
              ),
              SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => RegisterPage()),
                  );
                },
                style: ButtonStyle(
                  backgroundColor:
                      MaterialStateProperty.all<Color>(Colors.lightBlueAccent),
                ),
                child: Text(
                  "Kayıt olmak ister misin?",
                  style: GoogleFonts.comicNeue(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(width: 8),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ForgetPasswordPage()),
                  );
                },
                style: ButtonStyle(
                  backgroundColor:
                      MaterialStateProperty.all<Color>(Colors.lightBlueAccent),
                ),
                child: Text(
                  "Şifreni mi unuttun?",
                  style: GoogleFonts.comicNeue(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showResendDialogg({String message = ""}) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: Colors.lightBlueAccent,
            width: 2,
          ),
        ),
        child: Container(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Uyarı!",
                style: GoogleFonts.comicNeue(
                  fontWeight: FontWeight.w600,
                  fontSize: 24,
                  color: Colors.lightBlueAccent,
                ),
              ),
              SizedBox(
                height: 16,
              ),
              Text(
                message,
                textAlign: TextAlign.center,
                style: GoogleFonts.comicNeue(
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 24),
              Divider(
                color: Colors.white,
                thickness: 2,
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                style: ButtonStyle(
                  backgroundColor:
                      MaterialStateProperty.all<Color>(Colors.lightBlueAccent),
                ),
                child: Text(
                  "Tamam",
                  style: GoogleFonts.comicNeue(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> signIn() async {
    // Google oturum açma — kullanıcı iptali veya hata durumunda null döner
    final googleUser = await GoogleSignInApi.login();
    if (googleUser == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          'Oturum açma başarısız veya iptal edildi.',
          style: GoogleFonts.comicNeue(fontWeight: FontWeight.w600),
        ),
      ));
      return;
    }

    email = googleUser.email;
    final displayName = googleUser.displayName ?? '';
    final parts = displayName.split(' ');
    final String formattedName = parts.isNotEmpty && parts.first.isNotEmpty
        ? parts.first[0].toUpperCase() + parts.first.substring(1)
        : '';
    final String formattedLastName = parts.length > 1 && parts.last.isNotEmpty
        ? parts.last[0].toUpperCase() + parts.last.substring(1)
        : '';

    final result = await dbHelper.getUserByEmail(email);

    if (!mounted) return;

    if (result == null) {
      // Kayıtlı kullanıcı yok; Google kayıt sayfasına yönlendir
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          'Kullanıcı kayıtlı değil, kayıt sayfasına yönlendiriliyorsunuz.',
          style: GoogleFonts.comicNeue(fontWeight: FontWeight.w600),
        ),
      ));
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (context) => Googleregister(
          name: formattedName,
          lastname: formattedLastName,
          email: email,
        ),
      ));
    } else {
      final String formattedDateTime =
          DateFormat('dd.MM.yyyy HH:mm:ss').format(DateTime.now());
      final List<Log> logList = await dbHelper.getLogusername(result.username!);
      if (logList.isNotEmpty) {
        final existingLog = logList.first;
        await dbHelper.updateLog(existingLog.copyWith(
          girisTarih: formattedDateTime,
          yapilanIslem: 'Google ile giriş',
          durum: 1,
        ));
      }

      result.hesapAcik = 1;
      await dbHelper.updateUserhesap(result);

      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (context) => HomePage(
          user: result,
          letter: letter,
          name: formattedName,
          username: result.username,
          email: email,
          lastname: formattedLastName,
          game: widget.game,
        ),
      ));
    }
  }

  Future<void> girisYap(String kullaniciAdi, String sifre) async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final result = await dbHelper.checkUser(kullaniciAdi, sifre);
    final bool isAdmin = result?.isadmin == 1;
    final bool isVerified = result?.isVerified == 1;

    if (!mounted) return;

    if (result != null && isAdmin) {
      result.hesapAcik = 1;
      await dbHelper.updateUserhesap(result);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AdminPage(
            denemeiki: deneme,
            user: result,
            deneme: deneme,
            log: widget.log,
          ),
        ),
      );
    } else if (result != null && isVerified) {
      result.hesapAcik = 1;
      await dbHelper.updateUserhesap(result);

      final String formattedDateTime =
          DateFormat('dd.MM.yyyy HH:mm:ss').format(DateTime.now());
      // Giriş yapan kullanıcıya ait log kaydını güncelle
      final List<Log> logList = await dbHelper.getLogusername(result.username!);
      if (logList.isNotEmpty) {
        final existingLog = logList.first;
        await dbHelper.updateLog(existingLog.copyWith(
          girisTarih: formattedDateTime,
          yapilanIslem: 'Giriş',
          durum: 1,
        ));
      }

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => HomePage(
            user: result,
            letter: letter,
            name: result.name,
            username: result.username,
            email: result.email,
            lastname: result.lastname,
            game: widget.game,
          ),
        ),
      );
    } else if (result != null) {
      _showResendDialogg(message: 'Hesabınızı doğrulamanız gerekiyor.');
    } else {
      _showResendDialog();
    }
  }

  buildcizgi() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0),
      child: Row(
        children: [
          Expanded(
              child: Divider(
            thickness: 0.5,
            color: Colors.white,
          )),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Text(
              "Veya",
              style: GoogleFonts.comicNeue(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
              child: Divider(
            thickness: 0.5,
            color: Colors.white,
          ))
        ],
      ),
    );
  }

  Widget customSizedBox() => SizedBox(
        height: 20,
      );
  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('_password', _password));
    properties.add(StringProperty('_userName', _userName));
    properties.add(StringProperty('_errorMessage', _errorMessage));
  }

}
