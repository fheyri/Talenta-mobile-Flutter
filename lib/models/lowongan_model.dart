class LowonganModel {
  final int id;
  final String judul;
  final String tipe;
  final String durasi;
  final String gaji;
  final String periodeGaji;
  final List<String> tags;
  final String namaPerusahaan;
  final bool isVerified;
  final String lokasi;
  final String? logoUrl;
  final String? logoTag;
  final String waktuPosting;
  final String batasWaktu;
  final bool isBookmarked;
  final String? posterUrl;
  final String? deskripsi;
  final String? kualifikasi;
  final String? kategori;
  final String? pesanNotifikasi;
  final String? kontakHrNama;
  final String? kontakHrTelp;
  final String? applyUrl;

  const LowonganModel({
    required this.id,
    required this.judul,
    required this.tipe,
    required this.durasi,
    required this.gaji,
    this.periodeGaji = 'Month',
    this.tags = const ['Figma', 'Prototype', 'Internship'],
    required this.namaPerusahaan,
    this.isVerified = true,
    required this.lokasi,
    this.logoUrl,
    this.logoTag,
    required this.waktuPosting,
    required this.batasWaktu,
    this.isBookmarked = false,
    this.posterUrl,
    this.deskripsi,
    this.kualifikasi,
    this.kategori,
    this.pesanNotifikasi,
    this.kontakHrNama,
    this.kontakHrTelp,
    this.applyUrl,
  });

  LowonganModel copyWith({bool? isBookmarked}) {
    return LowonganModel(
      id: id,
      judul: judul,
      tipe: tipe,
      durasi: durasi,
      gaji: gaji,
      periodeGaji: periodeGaji,
      tags: tags,
      namaPerusahaan: namaPerusahaan,
      isVerified: isVerified,
      lokasi: lokasi,
      logoUrl: logoUrl,
      logoTag: logoTag,
      waktuPosting: waktuPosting,
      batasWaktu: batasWaktu,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      posterUrl: posterUrl,
      deskripsi: deskripsi,
      kualifikasi: kualifikasi,
      kategori: kategori,
      pesanNotifikasi: pesanNotifikasi,
      kontakHrNama: kontakHrNama,
      kontakHrTelp: kontakHrTelp,
      applyUrl: applyUrl,
    );
  }

  factory LowonganModel.fromJson(Map<String, dynamic> json) {
    return LowonganModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      judul: json['judul'] as String? ?? '',
      tipe: json['tipe'] as String? ?? 'Magang',
      durasi: json['durasi'] as String? ?? '',
      gaji: json['gaji'] as String? ?? '',
      periodeGaji: json['periode_gaji'] as String? ?? 'Month',
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['Figma', 'Prototype', 'Internship'],
      namaPerusahaan: json['nama_perusahaan'] as String? ?? '',
      isVerified: json['is_verified'] as bool? ?? true,
      lokasi: json['lokasi'] as String? ?? '',
      logoUrl: json['logo_url'] as String?,
      logoTag: json['logo_tag'] as String?,
      waktuPosting: json['waktu_posting'] as String? ?? '',
      batasWaktu: json['batas_waktu'] as String? ?? '',
      isBookmarked: json['is_bookmarked'] as bool? ?? false,
      posterUrl: json['poster_url'] as String?,
      deskripsi: json['deskripsi'] as String?,
      kualifikasi: json['kualifikasi'] as String?,
      kategori: json['kategori'] as String?,
      pesanNotifikasi: json['pesan_notifikasi'] as String?,
      kontakHrNama: json['kontak_hr_nama'] as String?,
      kontakHrTelp: json['kontak_hr_telp'] as String?,
      applyUrl: json['apply_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'judul': judul,
      'tipe': tipe,
      'durasi': durasi,
      'gaji': gaji,
      'periode_gaji': periodeGaji,
      'tags': tags,
      'nama_perusahaan': namaPerusahaan,
      'is_verified': isVerified,
      'lokasi': lokasi,
      'logo_url': logoUrl,
      'logo_tag': logoTag,
      'waktu_posting': waktuPosting,
      'batas_waktu': batasWaktu,
      'is_bookmarked': isBookmarked,
      'poster_url': posterUrl,
      'deskripsi': deskripsi,
      'kualifikasi': kualifikasi,
      'kategori': kategori,
      'pesan_notifikasi': pesanNotifikasi,
      'kontak_hr_nama': kontakHrNama,
      'kontak_hr_telp': kontakHrTelp,
      'apply_url': applyUrl,
    };
  }

  static List<LowonganModel> getDummyList() {
    return const [
      LowonganModel(
        id: 1,
        judul: 'Front-End Developer ( Internship )',
        tipe: 'Internship',
        durasi: '6 Bulan',
        gaji: 'Rp. 3.000.000 - 4.000.000/',
        periodeGaji: 'Month',
        tags: ['Laravel', 'Next.js', 'Figma'],
        namaPerusahaan: 'PT Solu Filantropi',
        isVerified: true,
        lokasi: 'Jakarta Selatan, DKI Jakarta',
        waktuPosting: '2 Menit yang lalu',
        batasWaktu: 'Batas : 17 Oktober 2026',
        isBookmarked: false,
        logoTag: 'solu',
      ),
      LowonganModel(
        id: 2,
        judul: 'Front-End Developer ( Internship )',
        tipe: 'Internship',
        durasi: '6 Bulan',
        gaji: 'Rp. 3.000.000 - 4.000.000/',
        periodeGaji: 'Month',
        tags: ['Laravel', 'Next.js', 'Figma'],
        namaPerusahaan: 'PT Solu Filantropi',
        isVerified: true,
        lokasi: 'Jakarta Selatan, DKI Jakarta',
        waktuPosting: '5 Menit yang lalu',
        batasWaktu: 'Batas : 17 Oktober 2026',
        isBookmarked: false,
        logoTag: 'solu',
      ),
      LowonganModel(
        id: 3,
        judul: 'Front-End Developer ( Internship )',
        tipe: 'Internship',
        durasi: '6 Bulan',
        gaji: 'Rp. 3.000.000 - 4.000.000/',
        periodeGaji: 'Month',
        tags: ['Laravel', 'Next.js', 'Figma'],
        namaPerusahaan: 'PT Solu Filantropi',
        isVerified: true,
        lokasi: 'Jakarta Selatan, DKI Jakarta',
        waktuPosting: '10 Menit yang lalu',
        batasWaktu: 'Batas : 17 Oktober 2026',
        isBookmarked: false,
        logoTag: 'solu',
      ),
    ];
  }

  static LowonganModel getFeaturedDummy() {
    return getFeaturedDummyList().first;
  }

  static List<LowonganModel> getFeaturedDummyList() {
    return const [
      LowonganModel(
        id: 100,
        judul: 'UIUX Designer',
        tipe: 'Internship',
        durasi: '6 Bulan',
        gaji: 'Rp. 3.000.000 - 4.000.000/',
        periodeGaji: 'Month',
        tags: ['Figma', 'Prototype', 'Internship'],
        namaPerusahaan: 'Bank Central Asia ( BCA )',
        isVerified: true,
        lokasi: 'Jakarta Pusat, DKI Jakarta',
        waktuPosting: 'Baru saja',
        batasWaktu: 'Batas : 17 Oktober 2026',
        isBookmarked: false,
        logoTag: 'bca',
      ),
      LowonganModel(
        id: 101,
        judul: 'Front-End Developer',
        tipe: 'Internship',
        durasi: '6 Bulan',
        gaji: 'Rp. 3.500.000 - 4.500.000/',
        periodeGaji: 'Month',
        tags: ['Flutter', 'React', 'Internship'],
        namaPerusahaan: 'PT Telkom Indonesia',
        isVerified: true,
        lokasi: 'Bandung & Jakarta',
        waktuPosting: '5 Menit yang lalu',
        batasWaktu: 'Batas : 17 Oktober 2026',
        isBookmarked: false,
        logoTag: 'telkom',
      ),
      LowonganModel(
        id: 102,
        judul: 'Backend Engineer',
        tipe: 'Internship',
        durasi: '6 Bulan',
        gaji: 'Rp. 3.200.000 - 4.200.000/',
        periodeGaji: 'Month',
        tags: ['Laravel', 'REST API', 'Internship'],
        namaPerusahaan: 'PT Solu Filantropi',
        isVerified: true,
        lokasi: 'Jakarta Selatan, DKI Jakarta',
        waktuPosting: '10 Menit yang lalu',
        batasWaktu: 'Batas : 17 Oktober 2026',
        isBookmarked: false,
        logoTag: 'solu',
      ),
      LowonganModel(
        id: 103,
        judul: 'Product Designer',
        tipe: 'Internship',
        durasi: '6 Bulan',
        gaji: 'Rp. 3.000.000 - 4.000.000/',
        periodeGaji: 'Month',
        tags: ['Design System', 'UI/UX', 'Internship'],
        namaPerusahaan: 'Bank Central Asia ( BCA )',
        isVerified: true,
        lokasi: 'Jakarta Pusat, DKI Jakarta',
        waktuPosting: '15 Menit yang lalu',
        batasWaktu: 'Batas : 17 Oktober 2026',
        isBookmarked: false,
        logoTag: 'bca',
      ),
    ];
  }

  static List<LowonganModel> getPeluangList() {
    return const [
      LowonganModel(
        id: 1,
        judul: 'Front-End Developer ( Internship )',
        tipe: 'Internship',
        durasi: '6 Bulan',
        gaji: 'Rp. 3.000.000 - 4.000.000/',
        periodeGaji: 'Month',
        tags: ['Laravel', 'Next.js', 'Figma'],
        namaPerusahaan: 'PT Solu Filantropi',
        isVerified: true,
        lokasi: 'Jakarta Selatan, DKI Jakarta',
        waktuPosting: '2 Menit yang lalu',
        batasWaktu: 'Batas : 17 Oktober 2026',
        isBookmarked: false,
        logoTag: 'solu',
      ),
      LowonganModel(
        id: 2,
        judul: 'Front-End Developer ( Internship )',
        tipe: 'Internship',
        durasi: '6 Bulan',
        gaji: 'Rp. 3.000.000 - 4.000.000/',
        periodeGaji: 'Month',
        tags: ['Laravel', 'Next.js', 'Figma'],
        namaPerusahaan: 'PT Solu Filantropi',
        isVerified: true,
        lokasi: 'Jakarta Selatan, DKI Jakarta',
        waktuPosting: '5 Menit yang lalu',
        batasWaktu: 'Batas : 17 Oktober 2026',
        isBookmarked: false,
        logoTag: 'solu',
      ),
      LowonganModel(
        id: 3,
        judul: 'Front-End Developer ( Internship )',
        tipe: 'Internship',
        durasi: '6 Bulan',
        gaji: 'Rp. 3.000.000 - 4.000.000/',
        periodeGaji: 'Month',
        tags: ['Laravel', 'Next.js', 'Figma'],
        namaPerusahaan: 'PT Solu Filantropi',
        isVerified: true,
        lokasi: 'Jakarta Selatan, DKI Jakarta',
        waktuPosting: '10 Menit yang lalu',
        batasWaktu: 'Batas : 17 Oktober 2026',
        isBookmarked: false,
        logoTag: 'solu',
      ),
      LowonganModel(
        id: 4,
        judul: 'Front-End Developer ( Internship )',
        tipe: 'Internship',
        durasi: '6 Bulan',
        gaji: 'Rp. 3.000.000 - 4.000.000/',
        periodeGaji: 'Month',
        tags: ['Laravel', 'Next.js', 'Figma'],
        namaPerusahaan: 'PT Solu Filantropi',
        isVerified: true,
        lokasi: 'Jakarta Selatan, DKI Jakarta',
        waktuPosting: '15 Menit yang lalu',
        batasWaktu: 'Batas : 17 Oktober 2026',
        isBookmarked: false,
        logoTag: 'solu',
      ),
      LowonganModel(
        id: 5,
        judul: 'Front-End Developer ( Internship )',
        tipe: 'Internship',
        durasi: '6 Bulan',
        gaji: 'Rp. 3.000.000 - 4.000.000/',
        periodeGaji: 'Month',
        tags: ['Laravel', 'Next.js', 'Figma'],
        namaPerusahaan: 'PT Solu Filantropi',
        isVerified: true,
        lokasi: 'Jakarta Selatan, DKI Jakarta',
        waktuPosting: '20 Menit yang lalu',
        batasWaktu: 'Batas : 17 Oktober 2026',
        isBookmarked: false,
        logoTag: 'solu',
      ),
    ];
  }
}
