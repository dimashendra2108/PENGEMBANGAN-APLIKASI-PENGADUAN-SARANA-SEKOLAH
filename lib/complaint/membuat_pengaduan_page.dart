import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:line_icons/line_icons.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import 'complaint_provider.dart';
import 'ringkasan_pengaduan_page.dart';

class MembuatPengaduanPage extends StatefulWidget {
  const MembuatPengaduanPage({super.key});

  @override
  State<MembuatPengaduanPage> createState() => _MembuatPengaduanPageState();
}

class _MembuatPengaduanPageState extends State<MembuatPengaduanPage> {
  final TextEditingController namaController = TextEditingController();
  final TextEditingController nisController = TextEditingController();
  final TextEditingController codeRandomController = TextEditingController();
  final TextEditingController deskripsiController = TextEditingController();

  String? selectedSarana;
  final List<String> saranaList = [
    'Semua',
    'ATK',
    'LAB Komputer',
    'Kursi',
    'Meja',
    'Kelas',
    'Alat Elektronik',
    'Kamar Mandi',
    'Ruang UKS',
    'AC',
    'APAR (Alat Pemadam Api Ringan)',
    'Tempat Sampah Terpilah',
    'Papan Mading',
    'Stok Obat-obatan & Perlengkapan Medis UKS',
    'Lainnya'
  ];

  String generateRandomCode() {
    const String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    Random random = Random();
    return List.generate(8, (index) => chars[random.nextInt(chars.length)])
        .join();
  }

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
        child: SingleChildScrollView(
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
                        "Buat Pengaduan",
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    FadeInUp(
                      duration: const Duration(milliseconds: 1300),
                      child: Text(
                        "Laporkan masalah yang Anda hadapi",
                        style: GoogleFonts.poppins(
                            color: Colors.white, fontSize: 18),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(60),
                    topRight: Radius.circular(60),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    children: <Widget>[
                      const SizedBox(height: 20),
                      FadeInUp(
                        duration: const Duration(milliseconds: 1400),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: const [
                              BoxShadow(
                                color: Color.fromRGBO(0, 0, 0, .3),
                                blurRadius: 20,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            children: <Widget>[
                              _buildInputField(
                                controller: namaController,
                                icon: LineIcons.user,
                                label: "Nama Siswa",
                                hint: "Masukkan Nama Lengkap",
                              ),
                              _buildInputField(
                                controller: nisController,
                                icon: LineIcons.identificationCard,
                                label: "NIS Siswa",
                                hint: "Masukkan NIS",
                              ),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  border: Border(
                                      bottom: BorderSide(
                                          color: Colors.grey.shade200)),
                                ),
                                child: Row(
                                  children: [
                                    Icon(LineIcons.key,
                                        color: Colors.blue.shade900),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: TextField(
                                        controller: codeRandomController,
                                        readOnly: true,
                                        decoration: InputDecoration(
                                          hintText: "Code Random",
                                          hintStyle: GoogleFonts.poppins(
                                              color: Colors.grey),
                                          border: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          codeRandomController.text =
                                              generateRandomCode();
                                        });
                                      },
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(right: 10),
                                        child: Text(
                                          "Generate",
                                          style: GoogleFonts.poppins(
                                            color: Colors.blue.shade900,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  border: Border(
                                      bottom: BorderSide(
                                          color: Colors.grey.shade200)),
                                ),
                                child: Row(
                                  children: [
                                    Icon(LineIcons.tools,
                                        color: Colors.blue.shade900),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: DropdownButton<String>(
                                        isExpanded: true,
                                        underline: const SizedBox(),
                                        hint: Text(
                                          "Pilih Sarana",
                                          style: GoogleFonts.poppins(
                                              color: Colors.grey),
                                        ),
                                        value: selectedSarana,
                                        items: saranaList.map((String value) {
                                          return DropdownMenuItem<String>(
                                            value: value,
                                            child: Text(
                                              value,
                                              style: GoogleFonts.poppins(),
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (String? newValue) {
                                          setState(() {
                                            selectedSarana = newValue;
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(LineIcons.fileAlt,
                                            color: Colors.blue.shade900),
                                        const SizedBox(width: 10),
                                        Text(
                                          "Deskripsi Pengaduan",
                                          style: GoogleFonts.poppins(
                                            color: Colors.grey,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: deskripsiController,
                                      maxLines: 4,
                                      decoration: InputDecoration(
                                        hintText:
                                            "Jelaskan pengaduan Anda di sini...",
                                        hintStyle: GoogleFonts.poppins(
                                            color: Colors.grey),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          borderSide: BorderSide(
                                              color: Colors.grey.shade300),
                                        ),
                                        contentPadding:
                                            const EdgeInsets.all(10),
                                      ),
                                    ),
                                  ],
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
                          onPressed: () {
                            String errorMessage = '';

                            if (namaController.text.isEmpty) {
                              errorMessage = 'Nama Siswa harus diisi';
                            } else if (nisController.text.isEmpty) {
                              errorMessage = 'NIS Siswa harus diisi';
                            } else if (codeRandomController.text.isEmpty) {
                              errorMessage =
                                  'Code Random harus di-generate terlebih dahulu';
                            } else if (selectedSarana == null) {
                              errorMessage = 'Sarana harus dipilih';
                            } else if (deskripsiController.text.isEmpty) {
                              errorMessage = 'Deskripsi Pengaduan harus diisi';
                            } else if (RegExp(r'\d').hasMatch(namaController.text)) {
                              errorMessage = 'Nama Siswa hanya boleh berisi huruf, tidak boleh ada angka';
                            } else if (!RegExp(r'^\d+$').hasMatch(nisController.text)) {
                              errorMessage = 'NIS Siswa hanya boleh berisi angka, tidak boleh ada huruf';
                            } else if (nisController.text.length != 4) {
                              errorMessage = 'NIS Siswa harus tepat 4 digit';
                            }

                            if (errorMessage.isNotEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(errorMessage),
                                  backgroundColor: Colors.red,
                                  duration: const Duration(seconds: 3),
                                  action: SnackBarAction(
                                    label: 'Tutup',
                                    textColor: Colors.white,
                                    onPressed: () {
                                      ScaffoldMessenger.of(context)
                                          .hideCurrentSnackBar();
                                    },
                                  ),
                                ),
                              );
                            } else {
                              Provider.of<ComplaintProvider>(context,
                                      listen: false)
                                  .addComplaint(
                                namaSiswa: namaController.text,
                                nisSiswa: nisController.text,
                                codeRandom: codeRandomController.text,
                                sarana: selectedSarana!,
                                deskripsi: deskripsiController.text,
                              );

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => RingkasanPengaduanPage(
                                    namaSiswa: namaController.text,
                                    nisSiswa: nisController.text,
                                    codeRandom: codeRandomController.text,
                                    sarana: selectedSarana!,
                                    deskripsi: deskripsiController.text,
                                  ),
                                ),
                              );
                            }
                          },
                          height: 50,
                          minWidth: double.infinity,
                          color: Colors.blue.shade900,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Center(
                            child: Text(
                              "Lanjutkan",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FadeInUp(
                        duration: const Duration(milliseconds: 1700),
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            side:
                                const BorderSide(color: Colors.grey, width: 2),
                            foregroundColor: Colors.blue.shade900,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(50),
                            ),
                            backgroundColor: Colors.blue.shade50,
                            padding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 24),
                          ),
                          child: Center(
                            child: Text(
                              "Batal",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 50),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required IconData icon,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue.shade900),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              decoration: InputDecoration(
                hintText: hint,
                labelText: label,
                labelStyle:
                    GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                hintStyle:
                    GoogleFonts.poppins(color: Colors.grey, fontSize: 14),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    namaController.dispose();
    nisController.dispose();
    codeRandomController.dispose();
    deskripsiController.dispose();
    super.dispose();
  }
}
