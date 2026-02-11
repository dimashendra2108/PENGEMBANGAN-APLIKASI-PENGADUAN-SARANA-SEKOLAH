import 'package:flutter/material.dart';

class ComplaintProvider extends ChangeNotifier {
  final List<Map<String, dynamic>> _complaints = [];

  List<Map<String, dynamic>> get complaints => _complaints;

  void addComplaint({
    required String namaSiswa,
    required String nisSiswa,
    required String codeRandom,
    required String sarana,
    required String deskripsi,
  }) {
    final newComplaint = {
      'namaSiswa': namaSiswa,
      'nisSiswa': nisSiswa,
      'codeRandom': codeRandom,
      'sarana': sarana,
      'deskripsi': deskripsi,
      'status': 'belum_dikerjakan',
      'tanggal': DateTime.now().toString().split(' ')[0],
    };
    _complaints.add(newComplaint);
    notifyListeners();
  }

  void updateComplaintStatus(int index, String newStatus) {
    if (index >= 0 && index < _complaints.length) {
      _complaints[index]['status'] = newStatus;
      notifyListeners();
    }
  }

  void deleteComplaint(int index) {
    if (index >= 0 && index < _complaints.length) {
      _complaints.removeAt(index);
      notifyListeners();
    }
  }

  int getComplaintCount() => _complaints.length;
}