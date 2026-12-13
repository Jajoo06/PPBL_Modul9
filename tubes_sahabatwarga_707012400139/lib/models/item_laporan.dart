class ItemLaporan {
  final String id;
  final String judul;
  final String lokasi;
  final String status; // 'Menunggu', 'Diproses', 'Selesai'
  final int jumlahDukungan;

  const ItemLaporan({
    required this.id,
    required this.judul,
    required this.lokasi,
    required this.status,
    this.jumlahDukungan = 0,
  });

  ItemLaporan copyWith({
    String? id,
    String? judul,
    String? lokasi,
    String? status,
    int? jumlahDukungan,
  }) {
    return ItemLaporan(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      lokasi: lokasi ?? this.lokasi,
      status: status ?? this.status,
      jumlahDukungan: jumlahDukungan ?? this.jumlahDukungan,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'lokasi': lokasi,
      'status': status,
      'jumlah_dukungan': jumlahDukungan,
    };
  }

  factory ItemLaporan.fromMap(Map<String, dynamic> map) {
    return ItemLaporan(
      id: map['id'] as String,
      judul: map['judul'] as String,
      lokasi: map['lokasi'] as String,
      status: map['status'] as String,
      jumlahDukungan: map['jumlah_dukungan'] as int,
    );
  }
}