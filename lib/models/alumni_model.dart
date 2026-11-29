class AlumniModel {
  final int id;
  final String nama;
  final String angkatan;
  final String namaPerusahaan;
  final bool isVerified;
  final String lokasi;
  final String testimoni;
  final String profesi;
  final String? avatarUrl;

  const AlumniModel({
    required this.id,
    required this.nama,
    required this.angkatan,
    required this.namaPerusahaan,
    this.isVerified = true,
    required this.lokasi,
    required this.testimoni,
    required this.profesi,
    this.avatarUrl,
  });

  factory AlumniModel.fromJson(Map<String, dynamic> json) {
    return AlumniModel(
      id: json['id'] as int? ?? 0,
      nama: json['nama'] as String? ?? '',
      angkatan: json['angkatan'] as String? ?? '',
      namaPerusahaan: json['nama_perusahaan'] as String? ?? '',
      isVerified: json['is_verified'] as bool? ?? true,
      lokasi: json['lokasi'] as String? ?? '',
      testimoni: json['testimoni'] as String? ?? '',
      profesi: json['profesi'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'angkatan': angkatan,
      'nama_perusahaan': namaPerusahaan,
      'is_verified': isVerified,
      'lokasi': lokasi,
      'testimoni': testimoni,
      'profesi': profesi,
      'avatar_url': avatarUrl,
    };
  }

  static List<AlumniModel> getDummyList() {
    return const [
      AlumniModel(
        id: 1,
        nama: 'Fachry Ahmad',
        angkatan: 'Alumni 2024',
        namaPerusahaan: 'PT Lorem Ipsum',
        isVerified: true,
        lokasi: 'Kab. Bogor',
        testimoni:
            'Lorem ipsum dolor sit amet, Consectetur lorem ipsum dolor sit amet consectetur, Lorem ipsum dolor sit amet consectetu.....',
        profesi: 'Full-Stack Developer',
      ),
      AlumniModel(
        id: 2,
        nama: 'Arvin Hadiyyatullah',
        angkatan: 'Alumni 2024',
        namaPerusahaan: 'PT Lorem Ipsum',
        isVerified: true,
        lokasi: 'Kab. Bogor',
        testimoni:
            'Lorem ipsum dolor sit amet, Consectetur lorem ipsum dolor sit amet consectetur, Lorem ipsum dolor sit amet consectetu.....',
        profesi: 'UI / UX Designer',
      ),
      AlumniModel(
        id: 3,
        nama: 'Sarah Oktavia',
        angkatan: 'Alumni 2023',
        namaPerusahaan: 'PT Lorem Ipsum',
        isVerified: true,
        lokasi: 'Kota Bandung',
        testimoni:
            'Pengalaman magang lewat TALENTA sangat membantu mengasah kompetensi teknis sebelum terjun langsung ke industri kerja.',
        profesi: 'Cloud Engineer',
      ),
    ];
  }
}
