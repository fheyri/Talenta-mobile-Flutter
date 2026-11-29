/// Model Modul & Detail Soal Tes Psikotes
class PsikotesModuleModel {
  final int id;
  final String tag;
  final String title;
  final String description;
  final String duration;
  final int durationMinutes;
  final int totalQuestions;
  final String testFormat;
  final int tokenCost;
  final int gratisPercobaan;
  final int percobaanUser;
  final int sisaGratis;
  final int maxScore;
  final List<String> instructions;
  final String tips;

  const PsikotesModuleModel({
    required this.id,
    this.tag = 'Minat & Bakat',
    required this.title,
    required this.description,
    required this.duration,
    this.durationMinutes = 35,
    this.totalQuestions = 45,
    this.testFormat = 'Pilihan Ganda',
    required this.tokenCost,
    this.gratisPercobaan = 0,
    this.percobaanUser = 0,
    this.sisaGratis = 0,
    this.maxScore = 100,
    this.instructions = const [
      'Perhatikan setiap pertanyaan dengan saksama dan jawab sesuai kondisi diri yang sebenarnya.',
      'Pilih jawaban yang paling sesuai tanpa ada jawaban benar atau salah.',
      'Selesaikan tes dalam batas waktu yang tersedia sebelum sesi berakhir otomatis.',
    ],
    this.tips =
        'Pastikan koneksi internet stabil dan cari tempat yang tenang selama tes berlangsung.',
  });

  static int _parseInt(dynamic value, int fallback) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  factory PsikotesModuleModel.fromJson(Map<String, dynamic> json) {
    final durationMinutes = _parseInt(
      json['duration_minutes'] ?? json['durasi_menit'],
      35,
    );
    return PsikotesModuleModel(
      id: _parseInt(json['id'], 1),
      tag: (json['tag'] ?? json['kategori'] ?? 'Minat & Bakat').toString(),
      title: (json['title'] ??
              json['judul'] ??
              'Tes Minat Karier ( Holland RIASEC )')
          .toString(),
      description: (json['description'] ??
              json['deskripsi'] ??
              'Tes terstandarisasi untuk mengidentifikasi kecenderungan minat kerja, tipe kepribadian vokasional (Realistic, Investigative, Artistic, Social, Enterprising, Conventional), serta lingkungan karier yang paling selaras dengan potensi dirimu.')
          .toString(),
      duration: (json['duration'] ?? json['durasi'] ?? '$durationMinutes Menit')
          .toString(),
      durationMinutes: durationMinutes,
      totalQuestions: _parseInt(
        json['total_questions'] ?? json['jumlah_soal'],
        0,
      ),
      testFormat: (json['test_format'] ??
              json['format_tes'] ??
              json['format'] ??
              'Pilihan Ganda')
          .toString(),
      tokenCost: _parseInt(json['token_cost'] ?? json['biaya_token'], 0),
      gratisPercobaan: _parseInt(json['gratis_percobaan'], 0),
      percobaanUser: _parseInt(json['percobaan_user'], 0),
      sisaGratis: _parseInt(json['sisa_gratis'], 0),
      maxScore: _parseInt(json['max_score'] ?? json['total_skor_maks'], 100),
      instructions: (json['instructions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [
            'Perhatikan setiap pertanyaan dengan saksama dan jawab sesuai kondisi diri yang sebenarnya.',
            'Pilih jawaban yang paling sesuai untuk mendapatkan hasil analisis yang akurat.',
            'Selesaikan tes dalam batas waktu $durationMinutes menit yang tersedia sebelum sesi berakhir otomatis.',
          ],
      tips: (json['tips'] ??
              'Pastikan koneksi internet stabil dan cari tempat yang tenang selama tes berlangsung.')
          .toString(),
    );
  }

  static List<PsikotesModuleModel> getDummyList() {
    return const [
      PsikotesModuleModel(
        id: 1,
        tag: 'Minat & Bakat',
        title: 'Tes Minat Karier ( Holland RIASEC )',
        description:
            'Tes terstandarisasi untuk mengidentifikasi kecenderungan minat kerja, tipe kepribadian vokasional (Realistic, Investigative, Artistic, Social, Enterprising, Conventional), serta lingkungan karier yang paling selaras dengan potensi dirimu.',
        duration: '35 Menit',
        durationMinutes: 35,
        totalQuestions: 45,
        testFormat: 'Pilihan Ganda',
        tokenCost: 3,
        instructions: [
          'Perhatikan setiap pertanyaan dengan saksama dan jawab sesuai kondisi diri yang sebenarnya.',
          'Pilih jawaban yang paling sesuai tanpa ada jawaban benar atau salah.',
          'Selesaikan tes dalam batas waktu 25 menit yang tersedia sebelum sesi berakhir otomatis.',
        ],
        tips: 'Pastikan koneksi internet stabil dan cari tempat yang tenang selama tes berlangsung.',
      ),
      PsikotesModuleModel(
        id: 2,
        tag: 'Kepribadian',
        title: 'Tes Kepribadian Kesiapan Kerja ( Big Five )',
        description:
            'Mengidentifikasi profil kepribadian utama dan kesesuaian budaya kerja untuk lingkungan profesional modern.',
        duration: '25 Menit',
        durationMinutes: 25,
        totalQuestions: 30,
        testFormat: 'Pilihan Ganda',
        tokenCost: 2,
        instructions: [
          'Jawablah secara spontan dan jujur tanpa terlalu lama mempertimbangkan satu pertanyaan.',
          'Tidak ada jawaban salah; semua opsi mencerminkan kecenderungan unik pribadimu.',
          'Pastikan mengisi seluruh butir soal agar laporan kepribadian dapat dihitung secara akurat.',
        ],
        tips: 'Pilihlah opsi yang paling mewakili respons alamiah Anda di tempat kerja atau sekolah.',
      ),
      PsikotesModuleModel(
        id: 3,
        tag: 'Logika & Numerik',
        title: 'Tes Kemampuan Numerik & Logika ( Matdas )',
        description:
            'Evaluasi ketelitian berhitung cepat, penalaran logis aritmetika, dan pemecahan masalah kuantitatif.',
        duration: '30 Menit',
        durationMinutes: 30,
        totalQuestions: 25,
        testFormat: 'Pilihan Ganda',
        tokenCost: 2,
        instructions: [
          'Siapkan kertas corat-coret dan alat tulis sebelum memulai.',
          'Dilarang menggunakan alat bantu hitung seperti kalkulator atau spreadsheet.',
          'Manfaatkan waktu sebaik mungkin, lewati soal yang dianggap sulit terlebih dahulu.',
        ],
        tips: 'Fokus pada ketelitian ketimbang terburu-buru mengerjakan semua soal.',
      ),
      PsikotesModuleModel(
        id: 4,
        tag: 'Ketahanan Kerja',
        title: 'Tes Ketahanan & Konsentrasi ( Kraepelin )',
        description:
            'Mengukur kecepatan, konsistensi ritme kerja, ketelitian, dan ketahanan terhadap tekanan mental beruntun.',
        duration: '20 Menit',
        durationMinutes: 20,
        totalQuestions: 50,
        testFormat: 'Input Angka',
        tokenCost: 2,
        instructions: [
          'Jumlahkan dua angka yang berdekatan dari bawah ke atas pada setiap kolom.',
          'Tuliskan hanya angka satuan dari hasil penjumlahan (misal 8+7=15, tulis 5).',
          'Pindah kolom secara serentak setiap kali aba-aba waktu berbunyi.',
        ],
        tips: 'Pertahankan ritme konsisten dan jangan panik bila tertinggal di kolom sebelumnya.',
      ),
    ];
  }
}

