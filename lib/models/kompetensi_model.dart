class KompetensiModel {
  final int kelengkapanPersen;
  final int totalKeahlian;
  final int totalSertifikasi;
  final int totalProyek;
  final String jurusan;

  const KompetensiModel({
    required this.kelengkapanPersen,
    required this.totalKeahlian,
    required this.totalSertifikasi,
    required this.totalProyek,
    required this.jurusan,
  });

  factory KompetensiModel.fromJson(Map<String, dynamic> json) {
    return KompetensiModel(
      kelengkapanPersen: json['kelengkapan_persen'] as int? ?? 0,
      totalKeahlian: json['total_keahlian'] as int? ?? 0,
      totalSertifikasi: json['total_sertifikasi'] as int? ?? 0,
      totalProyek: json['total_proyek'] as int? ?? 0,
      jurusan: json['jurusan'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kelengkapan_persen': kelengkapanPersen,
      'total_keahlian': totalKeahlian,
      'total_sertifikasi': totalSertifikasi,
      'total_proyek': totalProyek,
      'jurusan': jurusan,
    };
  }

  static KompetensiModel getDummy() {
    return const KompetensiModel(
      kelengkapanPersen: 75,
      totalKeahlian: 8,
      totalSertifikasi: 10,
      totalProyek: 4,
      jurusan: 'SIJA',
    );
  }
}
