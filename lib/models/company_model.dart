import 'lowongan_model.dart';

/// Model Item Lowongan pada Detail Perusahaan
class CompanyJobItem {
  final int id;
  final String title;
  final String companyName;
  final String? companyLogoUrl;
  final String? companyLogoTag;
  final String city;
  final String province;
  final String employmentType; // e.g. "Full Time", "Internship"
  final String workMode; // e.g. "On Site", "Remote", "Hybrid"
  final String deadline; // e.g. "17 Oktober 2026"
  final bool isClosed;
  final LowonganModel? rawJob;

  const CompanyJobItem({
    required this.id,
    required this.title,
    required this.companyName,
    this.companyLogoUrl,
    this.companyLogoTag,
    required this.city,
    required this.province,
    this.employmentType = 'Full Time',
    this.workMode = 'On Site',
    required this.deadline,
    this.isClosed = false,
    this.rawJob,
  });

  String get locationFormatted =>
      province.isNotEmpty ? '$city, $province' : city;
  String get tagFormatted => '$employmentType ( $workMode )';

  factory CompanyJobItem.fromJson(Map<String, dynamic> json) {
    final rawLokasi = (json['lokasi'] ?? '').toString().trim();
    final lokasiParts = rawLokasi
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final city = (json['city'] ??
            json['kota'] ??
            (lokasiParts.isNotEmpty ? lokasiParts.first : 'Indonesia'))
        .toString();
    final province = (json['province'] ??
            json['provinsi'] ??
            (lokasiParts.length > 1 ? lokasiParts.sublist(1).join(', ') : ''))
        .toString();
    final rawType =
        (json['employment_type'] ?? json['tipe_kerja'] ?? json['tipe'] ?? 'Full Time')
            .toString();
    final workMode = (json['work_mode'] ??
            json['sistem_kerja'] ??
            (rawType.toLowerCase().contains('remote')
                ? 'Remote'
                : rawType.toLowerCase().contains('hybrid')
                    ? 'Hybrid'
                    : 'On Site'))
        .toString();

    return CompanyJobItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? json['judul'] ?? '').toString(),
      companyName:
          (json['company_name'] ?? json['nama_perusahaan'] ?? json['perusahaan'] ?? '')
              .toString(),
      companyLogoUrl: (json['company_logo_url'] ?? json['logo_url']) as String?,
      companyLogoTag: (json['company_logo_tag'] ?? json['logo_tag']) as String?,
      city: city,
      province: province,
      employmentType: rawType,
      workMode: workMode,
      deadline: (json['deadline'] ?? json['batas'] ?? json['batas_waktu'] ?? '').toString(),
      isClosed: json['is_closed'] as bool? ?? false,
      rawJob: (json.containsKey('judul') || json.containsKey('deskripsi') || json.containsKey('lokasi'))
          ? LowonganModel.fromJson(json)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'company_name': companyName,
      'company_logo_url': companyLogoUrl,
      'company_logo_tag': companyLogoTag,
      'city': city,
      'province': province,
      'employment_type': employmentType,
      'work_mode': workMode,
      'deadline': deadline,
      'is_closed': isClosed,
    };
  }
}

/// Model Perusahaan Mitra TALENTA
class CompanyModel {
  final int id;
  final String? logoUrl;
  final String? logoTag;
  final String name;
  final String industry;
  final bool isVerified;
  final String city;
  final String province;
  final String websiteUrl;
  final String partnerLabel;
  final String about;
  final int openJobsCount;
  final List<CompanyJobItem> jobs;

  const CompanyModel({
    required this.id,
    this.logoUrl,
    this.logoTag,
    required this.name,
    required this.industry,
    this.isVerified = true,
    required this.city,
    required this.province,
    this.websiteUrl = 'https://www.bca.co.id',
    this.partnerLabel = 'BUMN Mitra',
    this.about =
        'PT Bank Central Asia Tbk (BCA) adalah perusahaan yang bergerak di sektor keuangan dan industri perbankan, yang menyediakan layanan perbankan transaksi, ritel, komersial, dan korporasi, serta memperluas bisnisnya ke bidang pembiayaan, asuransi, pasar modal, dan perbankan digital.',
    this.openJobsCount = 3,
    this.jobs = const [],
  });

  String get locationFormatted {
    if (city.isNotEmpty && province.isNotEmpty) {
      return '$city, $province';
    }
    return city.isNotEmpty ? city : (province.isNotEmpty ? province : 'Indonesia');
  }

  int get effectiveJobsCount => jobs.isNotEmpty ? jobs.length : openJobsCount;

  factory CompanyModel.fromJson(Map<String, dynamic> json, {List<dynamic>? jobsJson}) {
    List<CompanyJobItem> parsedJobs = [];
    if (jobsJson != null) {
      parsedJobs = jobsJson
          .map((item) => CompanyJobItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } else if (json['jobs'] is List) {
      parsedJobs = (json['jobs'] as List)
          .map((item) => CompanyJobItem.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    final hasExplicitJobs = jobsJson != null || json.containsKey('jobs');
    final name = (json['name'] ?? json['nama'] ?? '').toString();
    final effectiveJobs =
        (parsedJobs.isEmpty && !hasExplicitJobs) ? const <CompanyJobItem>[] : parsedJobs;

    final rawLokasi = (json['lokasi'] ?? json['alamat'] ?? '').toString().trim();
    final lokasiParts = rawLokasi
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final city = (json['city'] ??
            json['kota'] ??
            (lokasiParts.isNotEmpty ? lokasiParts.first : 'Indonesia'))
        .toString();
    final province = (json['province'] ??
            json['provinsi'] ??
            (lokasiParts.length > 1 ? lokasiParts.sublist(1).join(', ') : ''))
        .toString();

    return CompanyModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      logoUrl: (json['logo_url'] ?? json['logo']) as String?,
      logoTag: json['logo_tag'] as String?,
      name: name,
      industry: (json['industry'] ?? json['industri'] ?? 'Industri Mitra').toString(),
      isVerified: json['is_verified'] as bool? ?? true,
      city: city,
      province: province,
      websiteUrl: (json['website_url'] ?? json['website'] ?? '').toString(),
      partnerLabel: (json['partner_label'] ?? json['source'] ?? 'Mitra Industri').toString(),
      about: (json['about'] ??
              json['deskripsi'] ??
              'Perusahaan mitra BKK SMK Negeri 1 Cibinong yang membuka peluang karier bagi talenta muda.')
          .toString(),
      openJobsCount:
          (json['open_jobs_count'] ?? json['jumlah_lowongan'] as num?)?.toInt() ??
              effectiveJobs.length,
      jobs: effectiveJobs,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'logo_url': logoUrl,
      'logo_tag': logoTag,
      'name': name,
      'industry': industry,
      'is_verified': isVerified,
      'city': city,
      'province': province,
      'website_url': websiteUrl,
      'partner_label': partnerLabel,
      'about': about,
      'open_jobs_count': openJobsCount,
      'jobs': jobs.map((e) => e.toJson()).toList(),
    };
  }

  static List<CompanyJobItem> _buildDefaultJobsFor(String companyName) {
    return [
      const CompanyJobItem(
        id: 101,
        title: 'Front-End Developer ( Internship )',
        companyName: 'PT Solu Filantropi',
        companyLogoTag: 'solu',
        city: 'Jakarta Selatan',
        province: 'DKI Jakarta',
        employmentType: 'Full Time',
        workMode: 'On Site',
        deadline: '17 Oktober 2026',
        isClosed: false,
      ),
      const CompanyJobItem(
        id: 102,
        title: 'UIUX Designer ( Internship )',
        companyName: 'PT Solu Filantropi',
        companyLogoTag: 'solu',
        city: 'Jakarta Selatan',
        province: 'DKI Jakarta',
        employmentType: 'Full Time',
        workMode: 'On Site',
        deadline: '17 Oktober 2026',
        isClosed: false,
      ),
      const CompanyJobItem(
        id: 103,
        title: 'Graphic Designer ( Internship )',
        companyName: 'PT Solu Filantropi',
        companyLogoTag: 'solu',
        city: 'Jakarta Selatan',
        province: 'DKI Jakarta',
        employmentType: 'Full Time',
        workMode: 'On Site',
        deadline: '17 Oktober 2026',
        isClosed: false,
      ),
    ];
  }

  static List<CompanyModel> getDummyList() {
    return [
      CompanyModel(
        id: 1,
        logoTag: 'solu',
        name: 'PT Solu Filantropi',
        industry: 'Teknologi IT',
        isVerified: true,
        city: 'Jakarta Selatan',
        province: 'DKI Jakarta',
        websiteUrl: 'https://solu.filantropi.id',
        partnerLabel: 'Mitra Industri',
        about:
            'PT Solu Filantropi adalah perusahaan teknologi yang berdedikasi membangun ekosistem digital untuk pendidikan vokasi dan pemberdayaan generasi muda Indonesia.',
        openJobsCount: 3,
        jobs: _buildDefaultJobsFor('PT Solu Filantropi'),
      ),
      CompanyModel(
        id: 2,
        logoTag: 'bca',
        name: 'Bank Central Asia ( BCA )',
        industry: 'Media & Komunikasi',
        isVerified: true,
        city: 'Jakarta Selatan',
        province: 'DKI Jakarta',
        websiteUrl: 'https://www.bca.co.id',
        partnerLabel: 'BUMN Mitra',
        about:
            'PT Bank Central Asia Tbk (BCA) adalah perusahaan yang bergerak di sektor keuangan dan industri perbankan, yang menyediakan layanan perbankan transaksi, ritel, komersial, dan korporasi, serta memperluas bisnisnya ke bidang pembiayaan, asuransi, pasar modal, dan perbankan digital.',
        openJobsCount: 3,
        jobs: _buildDefaultJobsFor('Bank Central Asia ( BCA )'),
      ),
      CompanyModel(
        id: 3,
        logoTag: 'rocketindo',
        name: 'PT RocketIndo',
        industry: 'Media Komunikasi',
        isVerified: true,
        city: 'Jakarta Selatan',
        province: 'DKI Jakarta',
        websiteUrl: 'https://rocketindo.com',
        partnerLabel: 'Mitra Industri',
        about:
            'PT RocketIndo adalah agensi digital terkemuka yang membantu merek-merek ternama berkembang melalui strategi pemasaran inovatif dan eksekusi kreatif.',
        openJobsCount: 3,
        jobs: _buildDefaultJobsFor('PT RocketIndo'),
      ),
      CompanyModel(
        id: 4,
        logoTag: 'astra',
        name: 'PT Astra Internasional TBK',
        industry: 'Teknologi IT',
        isVerified: true,
        city: 'Jakarta Selatan',
        province: 'DKI Jakarta',
        websiteUrl: 'https://www.astra.co.id',
        partnerLabel: 'BUMN Mitra',
        about:
            'PT Astra International Tbk adalah salah satu konglomerasi terbesar di Indonesia dengan portofolio bisnis yang terdiversifikasi mulai dari otomotif, jasa keuangan, alat berat, agribisnis, hingga teknologi informasi.',
        openJobsCount: 3,
        jobs: _buildDefaultJobsFor('PT Astra Internasional TBK'),
      ),
      CompanyModel(
        id: 5,
        logoTag: 'tokopedia',
        name: 'Tokopedia ( GoTo Group )',
        industry: 'Media & Komunikasi',
        isVerified: true,
        city: 'Jakarta Selatan',
        province: 'DKI Jakarta',
        websiteUrl: 'https://www.tokopedia.com',
        partnerLabel: 'Mitra Industri',
        about:
            'Tokopedia adalah perusahaan teknologi Indonesia dengan misi mencapai pemerataan ekonomi secara digital, menghubungkan jutaan pembeli dan penjual.',
        openJobsCount: 3,
        jobs: _buildDefaultJobsFor('Tokopedia ( GoTo Group )'),
      ),
      CompanyModel(
        id: 6,
        logoTag: 'wika',
        name: 'PT Wijaya Karya ( WIKA )',
        industry: 'Teknologi IT',
        isVerified: true,
        city: 'Jakarta Selatan',
        province: 'DKI Jakarta',
        websiteUrl: 'https://www.wika.co.id',
        partnerLabel: 'BUMN Mitra',
        about:
            'PT Wijaya Karya (Persero) Tbk adalah salah satu BUMN konstruksi terkemuka di Indonesia yang membangun infrastruktur strategis nasional.',
        openJobsCount: 3,
        jobs: _buildDefaultJobsFor('PT Wijaya Karya ( WIKA )'),
      ),
    ];
  }
}
