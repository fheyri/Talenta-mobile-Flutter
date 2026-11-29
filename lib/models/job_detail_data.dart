class JobDetailData {
  final String? bannerUrl;
  final String? companyLogo;
  final String? logoTag;
  final String companyName;
  final bool isVerified;
  final String jobTitle;
  final String address;
  final String jobType;
  final String duration;
  final String workMode;
  final String salaryMin;
  final String salaryMax;
  final String salaryFormatted;
  final String description;
  final List<String> skills;
  final List<String> responsibilities;
  final List<String> requirements;
  final String contactName;
  final String contactPhone;
  final String registrationUrl;

  const JobDetailData({
    this.bannerUrl,
    this.companyLogo,
    this.logoTag,
    required this.companyName,
    this.isVerified = true,
    required this.jobTitle,
    required this.address,
    required this.jobType,
    required this.duration,
    required this.workMode,
    this.salaryMin = '1.000.000',
    this.salaryMax = '1.500.000',
    this.salaryFormatted = 'Rp. 1.000.000 - 1.500.000',
    required this.description,
    this.skills = const [],
    this.responsibilities = const [],
    this.requirements = const [],
    required this.contactName,
    required this.contactPhone,
    required this.registrationUrl,
  });

  factory JobDetailData.fromJson(Map<String, dynamic> json) {
    final skillsList = (json['skills'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const [];
    final respList = (json['responsibilities'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const [];
    final reqList = (json['requirements'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const [];

    final minSal = (json['salary_min'] ?? '1.000.000').toString();
    final maxSal = (json['salary_max'] ?? '1.500.000').toString();
    final formatted = json['salary_formatted']?.toString() ??
        (minSal.isNotEmpty && maxSal.isNotEmpty
            ? 'Rp. $minSal - $maxSal'
            : (json['gaji']?.toString() ?? 'Rp. 1.000.000 - 1.500.000'));

    return JobDetailData(
      bannerUrl: json['banner_url'] as String?,
      companyLogo: json['company_logo'] as String? ?? json['logo_url'] as String?,
      logoTag: json['logo_tag'] as String?,
      companyName: (json['company_name'] ?? json['nama_perusahaan'] ?? 'PT Solu Filantropi').toString(),
      isVerified: json['is_verified'] as bool? ?? true,
      jobTitle: (json['job_title'] ?? json['judul'] ?? 'Front End Developer ( Internship )').toString(),
      address: (json['address'] ?? json['lokasi'] ?? 'Jl. Kav. Polri Blok G. 49, Jagakarsa, Kota Jakarta Selatan').toString(),
      jobType: (json['job_type'] ?? json['tipe'] ?? 'Internship').toString(),
      duration: (json['duration'] ?? json['durasi'] ?? '6-8 Bulan').toString(),
      workMode: (json['work_mode'] ?? 'On Site').toString(),
      salaryMin: minSal,
      salaryMax: maxSal,
      salaryFormatted: formatted,
      description: (json['description'] ?? json['deskripsi'] ??
              'Kami membuka kesempatan bagi talenta muda SMK Negeri 1 Cibinong untuk bergabung dalam tim Software Engineering PT Solu Filantropi. Anda akan terlibat langsung dalam pembangunan komponen antarmuka sistem enterprise menggunakan standar modern front-end web stack.')
          .toString(),
      skills: skillsList.isNotEmpty
          ? skillsList
          : const [
              'Laravel',
              'Next.js',
              'Javascript',
              'React',
              'Vue.js',
              'Figma',
              'Prototyping',
              'API',
            ],
      responsibilities: respList.isNotEmpty
          ? respList
          : const [
              'Menerjemahkan desain Figma dan wireframe menjadi kode HTML/CSS Tailwind yang responsif.',
              'Berkolaborasi dengan tim backend dan QA dalam integrasi RESTful API.',
              'Memelihara standar kualitas clean code dan dokumentasi komponen internal.',
            ],
      requirements: reqList.isNotEmpty
          ? reqList
          : const [
              'Siswa aktif Kelas XII atau Alumni maksimal 1 tahun kelulusan.',
              'Memiliki portofolio mini web project yang pernah dikerjakan di sekolah.',
              'Bersedia hadir tatap muka di kantor Surabaya minimal 3 hari dalam seminggu.',
            ],
      contactName: (json['contact_name'] ?? json['kontak_hr_nama'] ?? 'Ibu Rahma').toString(),
      contactPhone: (json['contact_phone'] ?? json['kontak_hr_telp'] ?? '+62 831 7281 9922').toString(),
      registrationUrl: (json['registration_url'] ?? json['apply_url'] ?? 'https://solu.filantropi/internship').toString(),
    );
  }

  static JobDetailData getDummySolu() {
    return const JobDetailData(
      bannerUrl: 'assets/images/hiring_banner.jpg',
      companyLogo: 'assets/images/solu_logo.png',
      logoTag: 'solu',
      companyName: 'PT Solu Filantropi',
      isVerified: true,
      jobTitle: 'Front End Developer (\nInternship )',
      address: 'Jl. Kav. Polri Blok G. 49, Jagakarsa, Kota Jakarta Selatan',
      jobType: 'Internship',
      duration: '6-8 Bulan',
      workMode: 'On Site',
      salaryMin: '1.000.000',
      salaryMax: '1.500.000',
      salaryFormatted: 'Rp. 1.000.000 - 1.500.000',
      description:
          'Kami membuka kesempatan bagi talenta muda SMK Negeri 1 Cibinong untuk bergabung dalam tim Software Engineering PT Solu Filantropi. Anda akan terlibat langsung dalam pembangunan komponen antarmuka sistem enterprise menggunakan standar modern front-end web stack.',
      skills: [
        'Laravel',
        'Next.js',
        'Javascript',
        'React',
        'Vue.js',
        'Figma',
        'Prototyping',
        'API',
      ],
      responsibilities: [
        'Menerjemahkan desain Figma dan wireframe menjadi  kode HTML/CSS Tailwind yang responsif.',
        'Berkolaborasi dengan tim backend dan QA dalam integrasi RESTful API.',
        'Memelihara standar kualitas clean code dan dokumentasi komponen internal.',
      ],
      requirements: [
        'Siswa aktif Kelas XII atau Alumni maksimal 1 tahun kelulusan.',
        'Memiliki portofolio mini web project yang pernah dikerjakan di sekolah.',
        'Bersedia hadir tatap muka di kantor Surabaya minimal 3 hari dalam seminggu.',
      ],
      contactName: 'Ibu Rahma',
      contactPhone: '+62 831 7281 9922',
      registrationUrl: 'https://solu.filantropi/internship',
    );
  }
}

