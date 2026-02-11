import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:line_icons/line_icons.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class RiwayatPengaduanPage extends StatefulWidget {


  const RiwayatPengaduanPage({
    super.key,

  });

  @override
  State<RiwayatPengaduanPage> createState() => _RiwayatPengaduanPageState();
}

class _RiwayatPengaduanPageState extends State<RiwayatPengaduanPage> {
  String searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

  String _activeTanggal = 'Semua';
  String _activeBulan = 'Semua';
  String _activeKategori = 'Semua';
  String _activeStatus = 'Semua';

  final List<String> _listStatus = [
    'Semua',
    'Belum Dikerjakan',
    'Diproses',
    'Selesai'
  ];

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blue.shade900,
        title: Text(
          "Riwayat Pengaduan",
          style: GoogleFonts.poppins(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(LineIcons.arrowLeft, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildSearchAndFilterHeader(),
          _buildListStream(),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilterHeader() {
    return Container(
      color: Colors.blue.shade900,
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
                onChanged: (val) => setState(() => searchQuery = val),
                decoration: const InputDecoration(
                  hintText: "Cari Nama, NIS, Sarana, atau Kode...",
                  prefixIcon: Icon(LineIcons.search, size: 20),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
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
    return PopupMenuButton<String>(
      icon: const Icon(LineIcons.filter, color: Colors.white, size: 28),
      offset: const Offset(0, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      itemBuilder: (context) => [
        _buildNestedMenuItem("Kategori", _listKategori, _activeKategori,
            (v) => setState(() => _activeKategori = v)),
        _buildNestedMenuItem("Tanggal", _listTanggal, _activeTanggal,
            (v) => setState(() => _activeTanggal = v)),
        _buildNestedMenuItem("Bulan", _listBulan, _activeBulan,
            (v) => setState(() => _activeBulan = v)),
        _buildNestedMenuItem("Status", _listStatus, _activeStatus,
            (v) => setState(() => _activeStatus = v)),
        PopupMenuItem(
          onTap: () => setState(() {
            _activeKategori = 'Semua';
            _activeTanggal = 'Semua';
            _activeBulan = 'Semua';
            _activeStatus = 'Semua';
          }),
          child: const ListTile(
              leading: Icon(LineIcons.alternateRedo),
              title: Text("Reset Filter")),
        ),
      ],
    );
  }

  PopupMenuItem<String> _buildNestedMenuItem(String title, List<String> list,
      String activeVal, Function(String) onSelect) {
    return PopupMenuItem<String>(
      enabled: false,
      child: ExpansionTile(
        title: Text(title,
            style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black)),
        children: list
            .map((item) => ListTile(
                  title: Text(item,
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: activeVal == item
                              ? Colors.blue.shade900
                              : Colors.black87)),
                  onTap: () {
                    onSelect(item);
                    Navigator.pop(context);
                  },
                ))
            .toList(),
      ),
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
          if (snapshot.hasError)
            return const Center(child: Text("Terjadi kesalahan"));
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            DateTime? docDate = (data['timestamp'] as Timestamp?)?.toDate();

            String query = searchQuery.toLowerCase();

            bool mSearch = (data['namaSiswa'] ?? "")
                    .toString()
                    .toLowerCase()
                    .contains(query) ||
                (data['nisSiswa'] ?? "").toString().contains(query) ||
                (data['codeRandom'] ?? "")
                    .toString()
                    .toLowerCase()
                    .contains(query) ||
                (data['sarana'] ?? "").toString().toLowerCase().contains(query);

            bool mKat =
                _activeKategori == 'Semua' || data['sarana'] == _activeKategori;
            bool mTgl = _activeTanggal == 'Semua' ||
                (docDate != null && docDate.day.toString() == _activeTanggal);
            bool mBln = _activeBulan == 'Semua' ||
                (docDate != null && docDate.month == _monthMap[_activeBulan]);
            bool mStatus = _activeStatus == 'Semua' ||
                (data['status']
                        ?.toString()
                        .replaceAll('_', ' ')
                        .toLowerCase() ==
                    _activeStatus.toLowerCase());

            return mSearch && mKat && mTgl && mBln && mStatus;
          }).toList();

          return docs.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final complaint =
                        docs[index].data() as Map<String, dynamic>;
                    final docId = docs[index].id;
                    return _buildComplaintCard(complaint, index, docId);
                  },
                );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LineIcons.inbox, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 20),
          Text("Data Tidak Ditemukan",
              style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade600)),
          Text("Coba ganti filter atau kata kunci pencarian",
              style: GoogleFonts.poppins(
                  fontSize: 13, color: Colors.grey.shade500)),
        ],
      ),
    );
  }

  Widget _buildComplaintCard(
      Map<String, dynamic> complaint, int index, String docId) {
    Color statusColor = _getStatusColor(complaint['status']);
    String statusDisplay = _getStatusDisplay(complaint['status']);

    return GestureDetector(
      onTap: () => _showComplaintDetail(complaint),
      child: Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(
            color: Colors.grey.shade200,
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(complaint['namaSiswa'] ?? "",
                          style: GoogleFonts.poppins(
                              fontSize: 13, fontWeight: FontWeight.bold)),
                      Text("NIS: ${complaint['nisSiswa'] ?? '-'}",
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: Colors.grey)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(5)),
                        child: Text(complaint['sarana'] ?? "-",
                            style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: Colors.blue.shade900,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: statusColor)),
                    child: Text(statusDisplay,
                        style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: statusColor)),
                  ),
                ],
              ),
              const Divider(height: 20),
              Row(
                children: [
                  const Icon(LineIcons.calendar, size: 14, color: Colors.grey),
                  const SizedBox(width: 5),
                  Text(
                    complaint['timestamp'] != null
                        ? DateFormat('dd MMM yyyy').format(
                            (complaint['timestamp'] as Timestamp).toDate())
                        : "-",
                    style:
                        GoogleFonts.poppins(fontSize: 11, color: Colors.grey),
                  ),
                  const Spacer(),
                  Text(complaint['codeRandom'] ?? "",
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey)),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showComplaintDetail(Map<String, dynamic> complaint) {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (context) => DraggableScrollableSheet(
            expand: false,
            builder: (context, scrollController) => SingleChildScrollView(
                  controller: scrollController,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        Text(
                          "Detail Pengaduan",
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900,
                          ),
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        _buildDetailTile("Nama Siswa", complaint['namaSiswa'],
                            LineIcons.user),
                        const SizedBox(
                          height: 12,
                        ),
                        _buildDetailTile("NIS", complaint['nisSiswa'],
                            LineIcons.identificationCard),
                        const SizedBox(
                          height: 12,
                        ),
                        _buildDetailTile("Code Random", complaint['codeRandom'],
                            LineIcons.key),
                        const SizedBox(
                          height: 12,
                        ),
                        _buildDetailTile(
                            "Sarana", complaint['sarana'], LineIcons.tools),
                        const SizedBox(
                          height: 20,
                        ),
                        Text(
                          "Deskripsi Pengaduan",
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900,
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Text(
                            complaint['deskripsi'],
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.black87,
                              height: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        Text(
                          "Tanggapan Admin",
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900,
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Text(
                            complaint['balasanAdmin'] ?? "Belum ada tanggapan",
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        Text(
                          "Status Pengaduan",
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900,
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        _buildStatusTimeline(complaint['status']),
                        const SizedBox(
                          height: 30,
                        ),
                      ],
                    ),
                  ),
                )));
  }

  Widget _buildDetailTile(String label, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.blue.shade900,
            size: 20,
          ),
          const SizedBox(
            width: 12,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(
                height: 3,
              ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildStatusTimeline(String status) {
    List<Map<String, dynamic>> statuses = [
      {
        'title': 'Belum Dikerjakan',
        'isActive': status == 'belum_dikerjakan' ||
            status == 'diproses' ||
            status == 'selesai',
        'isCompleted': status == 'diproses' || status == 'selesai',
      },
      {
        'title': 'Disproses',
        'isActive': status == 'diproses' || status == 'selesai',
        'isCompleted': status == 'selesai',
      },
      {
        'title': 'Selesai',
        'isActive': status == 'selesai',
        'isCompleted': status == 'selesai',
      }
    ];

    return Column(
        children: List.generate(statuses.length, (index) {
      final item = statuses[index];
      final isLast = index == statuses.length - 1;
      final color =
          _getStatusColorByType(item['isActive'], item['isCompleted']);

      return Column(
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: item['isCompleted']
                    ? const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 16,
                      )
                    : Center(
                        child: Text(
                          '${index + 1}',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
              ),
              const SizedBox(
                width: 15,
              ),
              Text(
                item['title'],
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          if (!isLast)
            Padding(
              padding: const EdgeInsets.only(left: 14, top: 5, bottom: 5),
              child: Container(
                width: 2,
                height: 30,
                color: color,
              ),
            )
        ],
      );
    }));
  }

  Color _getStatusColorByType(bool isActive, bool isCompleted) {
    if (isCompleted) return Colors.green;
    if (isActive) return Colors.orange;
    return Colors.grey.shade300;
  }

  Color _getStatusColor(String? status) {
    if (status == 'belum dikerjakan') return Colors.red;
    if (status == 'diproses') return Colors.orange;
    if (status == 'selesai') return Colors.green;
    return Colors.grey;
  }

  String _getStatusDisplay(String? status) {
    if (status == 'belum dikerjakan') return 'BELUM DIKERJAKAN';
    if (status == 'diproses') return 'DIPROSES';
    if (status == 'selesai') return 'SELESAI';
    return 'TIDAK DIKETAHUI';
  }
}
