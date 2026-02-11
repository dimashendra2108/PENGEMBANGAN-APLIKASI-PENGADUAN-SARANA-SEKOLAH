import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:line_icons/line_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'student_home.dart';

class StudentLoginPage extends StatefulWidget {
  const StudentLoginPage({super.key});

  @override
  State<StudentLoginPage> createState() => _StudentLoginPageState();
}

class _StudentLoginPageState extends State<StudentLoginPage> {
  TextEditingController namaController = TextEditingController();
  TextEditingController nisController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: [
              Colors.blue.shade900,
              Colors.blue.shade800,
              Colors.blue.shade400
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SizedBox(height: 80),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  FadeInUp(
                    duration: const Duration(milliseconds: 1000),
                    child: Text(
                      "Login Siswa",
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 40,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 10),
                  FadeInUp(
                    duration: const Duration(milliseconds: 1300),
                    child: Text(
                      "Masuk ke akun siswa Anda",
                      style: GoogleFonts.poppins(
                          color: Colors.white, fontSize: 18),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                decoration:const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(60),
                    topRight: Radius.circular(60),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: ListView(
                    children: <Widget>[
                      const SizedBox(height: 40),
                      FadeInUp(
                        duration: const Duration(milliseconds: 1400),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Color.fromRGBO(0, 0, 0, .3),
                                blurRadius: 20,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            children: <Widget>[
                              Container(
                                padding:const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Colors.grey.shade200,
                                    ),
                                  ),
                                ),
                                child: TextField(
                                  controller: namaController,
                                  decoration: InputDecoration(
                                    hintText: "Nama Siswa",
                                    hintStyle:
                                        GoogleFonts.poppins(color: Colors.grey),
                                    border: InputBorder.none,
                                    prefixIcon: Icon(LineIcons.user,
                                        color: Colors.blue.shade900),
                                  ),
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.all(10),
                                child: TextField(
                                  controller: nisController,
                                  decoration: InputDecoration(
                                    hintText: "NIS Siswa",
                                    hintStyle:
                                        GoogleFonts.poppins(color: Colors.grey),
                                    border: InputBorder.none,
                                    prefixIcon: Icon(
                                        LineIcons.identificationCard,
                                        color: Colors.blue.shade900),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      FadeInUp(
                        duration: const Duration(milliseconds: 1600),
                        child: MaterialButton(
                          onPressed: () async {
                            String nama = namaController.text.trim();
                            String nis = nisController.text.trim();

                            RegExp nameRegExp = RegExp(r"^[a-zA-Z\s]+$");
                            RegExp nisRegExp = RegExp(r"^[0-9]+$");

                            if (nama.isEmpty || nis.isEmpty) {
                              _showSnackBar("Nama dan NIS tidak boleh kosong");
                            } else if (!nameRegExp.hasMatch(nama)) {
                              _showSnackBar("Nama hanya boleh berisi huruf");
                            } else if (nama.length < 5) {
                              _showSnackBar("Nama minimal harus 5 karakter");
                            } else if (!nisRegExp.hasMatch(nis)) {
                              _showSnackBar("NIS hanya boleh berisi angka");
                            } else if (nis.length != 10) {
                              _showSnackBar("NIS harus 10 digit");
                            } else {
  
                              SharedPreferences prefs =
                                  await SharedPreferences.getInstance();
                              await prefs.setBool('isLoggedIn', true);
                              await prefs.setString('role', 'siswa');
                              await prefs.setString('namaSiswa', nama);
                              await prefs.setString('nisSiswa', nis);

                              Navigator.pushReplacement(
                                 context,
                                MaterialPageRoute(
                                  builder: (context) => const StudentHomePage(
                                  ),
                                ),
                              );
                            }
                          },
                          height: 50,
                          color: Colors.blue.shade900,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Center(
                            child: Text(
                              "Login",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      FadeInUp(
                        duration: const Duration(milliseconds: 1700),
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Center(
                            child: Text(
                              "Kembali ke Pilihan Login",
                              style: GoogleFonts.poppins(
                                color: Colors.blue.shade900,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    namaController.dispose();
    nisController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
}
