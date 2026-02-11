import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:line_icons/line_icons.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _balasanController = TextEditingController();

  String _activeTanggal = 'Semua';
  String _activeBulan = 'Semua';
  String _activeKategori = 'Semua';
  String _selectedStatusTemp = '';
  DateTime? _lastPressedAt;
  final List<String> _listTanggal = [
    'Semua',
    ...List.generate(31, (i) => (i + 1).toString())
  ];
  final List<String> _listBulan = [
    'Semua',
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember'
  ];
  final List<String> _listKategori = [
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

  final Map<String, int> _monthMap = {
    'Januari': 1,
    'Februari': 2,
    'Maret': 3,
    'April': 4,
    'Mei': 5,
    'Juni': 6,
    'Juli': 7,
    'Agustus': 8,
    'September': 9,
    'Oktober': 10,
    'November': 11,
    'Desember': 12
  };

  Future<void> _updateStatus(String docId, String newStatus) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await FirebaseFirestore.instance
          .collection('pengaduan')
          .doc(docId)
          .update({
        'status': newStatus,
        'balasanAdmin': _balasanController.text.trim(),
        'lastUpdate': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(context);
        Navigator.pop(context);
        _balasanController.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Data berhasil diperbarui"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      Navigator.pop(context);
      debugPrint("Gagal update: $e");
    }
  }

  Future<void> _generatePDF(List<QueryDocumentSnapshot> docs) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(20),
        build: (pw.Context context) {
          return [
            pw.Header(
                level: 0,
                child: pw.Text("Laporan Pengaduan Sarana Prasarana",
                    style: pw.TextStyle(
                        fontSize: 18, fontWeight: pw.FontWeight.bold))),

            pw.Text(
                "Tanggal Cetak: ${DateFormat('dd MMMM yyyy').format(DateTime.now())}",
                style: const pw.TextStyle(fontSize: 10)),
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                  fontSize: 9),
              cellStyle: const pw.TextStyle(fontSize: 8),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.red900),
              columnWidths: {
                0: const pw.FlexColumnWidth(2),
                1: const pw.FlexColumnWidth(1.5),
                2: const pw.FlexColumnWidth(2),
                3: const pw.FlexColumnWidth(3),
                4: const pw.FlexColumnWidth(3),
                5: const pw.FlexColumnWidth(1.5),
                6: const pw.FlexColumnWidth(1.5),
              },
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.center,
                2: pw.Alignment.centerLeft,
                3: pw.Alignment.centerLeft,
                4: pw.Alignment.centerLeft,
                5: pw.Alignment.center,
                6: pw.Alignment.center,
              },
              headers: [
                'Nama',
                'NIS',
                'Sarana',
                'Deskripsi',
                'Balasan',
                'Status',
                'Tgl'
              ],
              data: docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                String tgl = "-";
                if (data['timestamp'] != null) {
                  tgl = DateFormat('dd/MM/yy')
                      .format((data['timestamp'] as Timestamp).toDate());
                }
                return [
                  data['namaSiswa'] ?? '-',
                  data['nisSiswa'] ?? '-',
                  data['sarana'] ?? '-',
                  data['deskripsi'] ?? '-',
                  data['balasan'] ?? '-',
                  data['status'] ?? '-',
                  tgl,
                ];
              }).toList(),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Laporan_Pengaduan.pdf',
    );

    Future<void> _updateStatus(String docId, String newStatus) async {
      try {

        await FirebaseFirestore.instance
            .collection(
                'pengaduan') 
            .doc(docId)
            .update({
          'status': newStatus,
          'balasanAdmin':
              _balasanController.text, 
          'lastUpdate': FieldValue.serverTimestamp(),
        });

        if (mounted) {
          _balasanController.clear();
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Berhasil mengirim tanggapan!")),
          );
        }
      } catch (e) {
        print("Error Update: $e");
      }
    }
  }

  Future<void> _deletePengaduan(String docId) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await FirebaseFirestore.instance
          .collection('pengaduan')
          .doc(docId)
          .delete();

      if (mounted) {
        Navigator.pop(context);  
        Navigator.pop(context); 
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Data pengaduan berhasil dihapus"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      Navigator.pop(context); 
      debugPrint("Gagal menghapus: $e");
    }
  }

  Future<void> _deleteTanggapan(String docId) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await FirebaseFirestore.instance
          .collection('pengaduan')
          .doc(docId)
          .update({
        'balasanAdmin': "", 
        'lastUpdate': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(context); 
        _balasanController.clear();

        setState(() {});

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Tanggapan berhasil dihapus"),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      Navigator.pop(context);
      debugPrint("Gagal menghapus tanggapan: $e");
    }
  }

  void _confirmDelete(String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Hapus Laporan?"),
        content: const Text("Data yang dihapus tidak dapat dikembalikan."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => _deletePengaduan(docId),
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDetailDialog(Map<String, dynamic> data, String docId) {
    _balasanController.text = data['balasanAdmin'] ?? '';
    _selectedStatusTemp = data['status'] ?? 'belum dikerjakan';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context)
                .viewInsets
                .bottom, 
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                    child: Container(
                        width: 50,
                        height: 5,
                        decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(10)))),
                const SizedBox(height: 20),
                Text("Beri Tanggapan & Status",
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.red.shade900)),
                const Divider(),

                _detailRow("Sarana", data['sarana']),
                _detailRow("Laporan Siswa", data['deskripsi'] ?? "-"),
                const SizedBox(height: 15),

                Row(
                  children: [
                    Text("Tanggapan Anda:",
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.red.shade900)),
                    if (_balasanController.text.isNotEmpty)
                      TextButton.icon(
                        onPressed: () {
                          _deleteTanggapan(docId);
                        },
                        icon: const Icon(LineIcons.times,
                            size: 16, color: Colors.orange),
                        label: Text("Hapus Teks",
                            style: GoogleFonts.poppins(
                                color: Colors.orange, fontSize: 12)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _balasanController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: "Tulis tanggapan Anda...",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                ),
                const SizedBox(height: 20),

                Text("Pilih Status Terkini:",
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.red.shade900)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildStatusSelectionBtn(
                        "Belum", "belum dikerjakan", Colors.red, setModalState),
                    const SizedBox(width: 8),
                    _buildStatusSelectionBtn(
                        "Proses", "diproses", Colors.orange, setModalState),
                    const SizedBox(width: 8),
                    _buildStatusSelectionBtn(
                        "Selesai", "selesai", Colors.green, setModalState),
                  ],
                ),
                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _updateStatus(docId, _selectedStatusTemp);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade900,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.check_circle, color: Colors.white),
                    label: Text("SUBMIT PERUBAHAN",
                        style: GoogleFonts.poppins(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBtn(String label, String key, Color color, String id) {
    return Expanded(
      child: ElevatedButton(
        onPressed: () => _updateStatus(id, key),
        style: ElevatedButton.styleFrom(backgroundColor: color),
        child: Text(label,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 10)),
      ),
    );
  }

  Widget _detailRow(String label, dynamic val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.red.shade900)),
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Text(val.toString(),
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87)),
        ),
      ]),
    );
  }

  Widget _buildStatusSelectionBtn(
      String label, String key, Color color, StateSetter setModalState) {
    bool isSelected = _selectedStatusTemp == key;

    return Expanded(
      child: InkWell(
        onTap: () {
          setModalState(() {
            _selectedStatusTemp = key;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color : color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? Colors.grey.shade300 : color.withOpacity(0.5),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                color: isSelected ? Colors.white : color,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final now = DateTime.now();
        if (_lastPressedAt == null ||
            now.difference(_lastPressedAt!) > const Duration(seconds: 2)) {
          _lastPressedAt = now;
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Klik sekali lagi untuk keluar")));
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        floatingActionButton: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('pengaduan')
              .orderBy('timestamp', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            return FloatingActionButton.extended(
              onPressed: () {
                if (snapshot.hasData) {
                  var filteredDocs = snapshot.data!.docs.where((doc) {
                    var data = doc.data() as Map<String, dynamic>;
                    DateTime? docDate =
                        (data['timestamp'] as Timestamp?)?.toDate();
                    bool mSearch = data['namaSiswa']
                            .toString()
                            .toLowerCase()
                            .contains(_searchQuery.toLowerCase()) ||
                        data['nisSiswa'].toString().contains(_searchQuery);
                    bool mKat = _activeKategori == 'Semua' ||
                        data['sarana'] == _activeKategori;
                    bool mTgl = _activeTanggal == 'Semua' ||
                        (docDate != null &&
                            docDate.day.toString() == _activeTanggal);
                    bool mBln = _activeBulan == 'Semua' ||
                        (docDate != null &&
                            docDate.month == _monthMap[_activeBulan]);
                    return mSearch && mKat && mTgl && mBln;
                  }).toList();

                  if (filteredDocs.isNotEmpty) {
                    _generatePDF(filteredDocs);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text("Tidak ada data untuk dicetak")));
                  }
                }
              },
              backgroundColor: Colors.red.shade900,
              icon: const Icon(LineIcons.pdfFile, color: Colors.white),
              label: Text("Cetak PDF",
                  style: GoogleFonts.poppins(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            );
          },
        ),
        backgroundColor: Colors.white,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.red.shade900,
          title: Text("Admin Dashboard",
              style: GoogleFonts.poppins(
                  color: Colors.white, fontWeight: FontWeight.bold)),
          actions: [_buildLogoutButton()],
        ),
        body: Column(
          children: [
            _buildSearchAndFilterHeader(),
            _buildTotalDataWidget(),
            _buildActiveFilterChips(),
            _buildListStream(),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalDataWidget() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('pengaduan')
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        int totalData = 0;
        
        if (snapshot.hasData) {
          var docs = snapshot.data!.docs.where((doc) {
            var data = doc.data() as Map<String, dynamic>;
            DateTime? docDate = (data['timestamp'] as Timestamp?)?.toDate();
            
            String query = _searchQuery.toLowerCase();
            bool mSearch = 
                (data['namaSiswa'] ?? "").toString().toLowerCase().contains(query) ||
                (data['nisSiswa'] ?? "").toString().contains(query) ||
                (data['sarana'] ?? "").toString().toLowerCase().contains(query) ||
                (data['codeRandom'] ?? "").toString().toLowerCase().contains(query);
            
            bool mKat = _activeKategori == 'Semua' || data['sarana'] == _activeKategori;
            bool mTgl = _activeTanggal == 'Semua' ||
                (docDate != null && docDate.day.toString() == _activeTanggal);
            bool mBln = _activeBulan == 'Semua' ||
                (docDate != null && docDate.month == _monthMap[_activeBulan]);

            return mSearch && mKat && mTgl && mBln;
          }).toList();
          
          totalData = docs.length;
        }
        
        return Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Total Pengaduan Siswa",
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    totalData.toString(),
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      color: Colors.red.shade900,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Icon(
                  LineIcons.fileAlt,
                  size: 40,
                  color: Colors.red.shade900,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchAndFilterHeader() {
    return Container(
      color: Colors.red.shade900,
      padding: const EdgeInsets.fromLTRB(20, 0, 15, 15),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 45,
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(10)),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: const InputDecoration(
                  hintText: "Cari Nama, NIS, Sarana, atau Kode...",
                  prefixIcon: Icon(LineIcons.search),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _buildFilterMenuButton(),
        ],
      ),
    );
  }

  Widget _buildFilterMenuButton() {
    return Theme(
      data: Theme.of(context).copyWith(cardColor: Colors.white),
      child: PopupMenuButton<String>(
        icon: const Icon(LineIcons.filter, color: Colors.white, size: 30),
        tooltip: "Filter Data",
        offset: const Offset(0, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        itemBuilder: (context) => [
          _buildNestedMenuItem("Kategori", _listKategori, _activeKategori,
              (v) => setState(() => _activeKategori = v)),
          _buildNestedMenuItem("Tanggal", _listTanggal, _activeTanggal,
              (v) => setState(() => _activeTanggal = v)),
          _buildNestedMenuItem("Bulan", _listBulan, _activeBulan,
              (v) => setState(() => _activeBulan = v)),
          PopupMenuItem(
            onTap: () => setState(() {
              _activeKategori = 'Semua';
              _activeTanggal = 'Semua';
              _activeBulan = 'Semua';
            }),
            child:const Row(children: const [
              Icon(LineIcons.alternateRedo, size: 18),
              SizedBox(width: 10),
              Text("Reset Semua")
            ]),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _buildNestedMenuItem(String title, List<String> list,
      String activeVal, Function(String) onSelect) {
    return PopupMenuItem<String>(
      enabled: false,
      child: Theme(
        data: ThemeData().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(title,
              style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.black,
                  fontWeight: FontWeight.bold)),
          leading: Icon(LineIcons.tasks, color: Colors.red.shade900),
          tilePadding: EdgeInsets.zero,
          children: list
              .map((item) => ListTile(
                    title: Text(item,
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: activeVal == item
                                ? Colors.red
                                : Colors.black87)),
                    dense: true,
                    onTap: () {
                      onSelect(item);
                      Navigator.pop(context);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildActiveFilterChips() {
    if (_activeKategori == 'Semua' &&
        _activeTanggal == 'Semua' &&
        _activeBulan == 'Semua') return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(10),
      child: Wrap(
        spacing: 5,
        children: [
          if (_activeKategori != 'Semua') _chipInfo("Kat: $_activeKategori"),
          if (_activeTanggal != 'Semua') _chipInfo("Tgl: $_activeTanggal"),
          if (_activeBulan != 'Semua') _chipInfo("Bln: $_activeBulan"),
        ],
      ),
    );
  }

  Widget _chipInfo(String label) {
    return Chip(
      label: Text(label,
          style: const TextStyle(fontSize: 10, color: Colors.white)),
      backgroundColor: Colors.blueGrey,
      padding: EdgeInsets.zero,
    );
  }

  Widget _buildListStream() {
    return Expanded(
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('pengaduan')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          var docs = snapshot.data!.docs.where((doc) {
            var data = doc.data() as Map<String, dynamic>;
            DateTime? docDate = (data['timestamp'] as Timestamp?)?.toDate();
            
            String query = _searchQuery.toLowerCase();
            bool mSearch = 
                (data['namaSiswa'] ?? "").toString().toLowerCase().contains(query) ||
                (data['nisSiswa'] ?? "").toString().contains(query) ||
                (data['sarana'] ?? "").toString().toLowerCase().contains(query) ||
                (data['codeRandom'] ?? "").toString().toLowerCase().contains(query);

            bool mKat = _activeKategori == 'Semua' || data['sarana'] == _activeKategori;
            bool mTgl = _activeTanggal == 'Semua' ||
                (docDate != null && docDate.day.toString() == _activeTanggal);
            bool mBln = _activeBulan == 'Semua' ||
                (docDate != null && docDate.month == _monthMap[_activeBulan]);

            return mSearch && mKat && mTgl && mBln;
          }).toList();

          if (docs.isEmpty)
            return  Center(
                child: Text("Tidak ada data pengaduan",
                    style: GoogleFonts.poppins(color: Colors.grey)));

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              String docId = docs[index].id;

              String tglLaporan = "-";
              if (data['timestamp'] != null) {
                tglLaporan = DateFormat('dd MMM yyyy')
                    .format((data['timestamp'] as Timestamp).toDate());
              }

              Color statusColor = Colors.grey;
              String statusText = data['status'] ?? "belum dikerjakan";
              if (statusText == 'belum dikerjakan') statusColor = Colors.red;
              if (statusText == 'diproses') statusColor = Colors.orange;
              if (statusText == 'selesai') statusColor = Colors.green;

              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: BorderSide(color: Colors.grey.shade200)),
                child: InkWell(
                  onTap: () => _showDetailDialog(data, docId),
                  borderRadius: BorderRadius.circular(15),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(data['namaSiswa'] ?? "Tanpa Nama",
                                      style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 15, vertical: 7),
                                    decoration: BoxDecoration(
                                        color: statusColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                            color:
                                                statusColor.withOpacity(0.5))),
                                    child: Text(
                                      statusText.toUpperCase(),
                                      style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: statusColor),
                                    ),
                                  ),
                                ],
                              ),
                              Text("NIS: ${data['nisSiswa'] ?? '-'}",
                                  style: GoogleFonts.poppins(
                                      fontSize: 11, color: Colors.grey)),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                        color: Colors.red.shade50,
                                        borderRadius: BorderRadius.circular(5)),
                                    child: Text(data['sarana'] ?? "-",
                                        style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            color: Colors.red.shade900,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                  IconButton(
                                    onPressed: () => _confirmDelete(docId),
                                    icon: const Icon(LineIcons.alternateTrash,
                                        color: Colors.red, size: 20),
                                  ),
                                ],
                              ),
                              const Divider(height: 20),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(LineIcons.calendarAlt,
                                          size: 10, color: Colors.grey),
                                      const SizedBox(width: 5),
                                      Text(tglLaporan,
                                          style: GoogleFonts.poppins(
                                              fontSize: 10,
                                              color: Colors.grey)),
                                    ],
                                  ),
                                  Text(data['codeRandom'] ?? "",
                                      style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blueGrey)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatusChip(String? status) {
    Color color = Colors.grey;
    if (status == 'belum dikerjakan') color = Colors.red;
    if (status == 'diproses') color = Colors.orange;
    if (status == 'selesai') color = Colors.green;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8)),
      child: Text(
        status == 'belum dikerjakan' ? 'Belum' : (status ?? 'N/A'),
        style: GoogleFonts.poppins(
            color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return IconButton(
      icon: const Icon(Icons.logout, color: Colors.white),
      onPressed: () {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            title: Text("Log Out",
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            content: Text("Apakah Anda yakin ingin keluar?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Batal",
                    style: GoogleFonts.poppins(color: Colors.grey)),
              ),
              TextButton(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  await prefs.setBool('isLoggedIn', false);
                  await prefs.remove('role');
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(
                        context, '/landing', (route) => false);
                  }
                },
                child: Text("Ya, Keluar",
                    style: GoogleFonts.poppins(
                        color: Colors.red.shade900,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }
}
