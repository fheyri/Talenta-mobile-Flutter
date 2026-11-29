import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/app_fonts.dart';
import '../../../models/company_model.dart';
import '../../../models/job_detail_data.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/auth_service.dart';
import '../peluang/detail_lowongan_page.dart';

/// Halaman Detail Perusahaan TALENTA
/// Ukuran layar iPhone 390x844 portrait, font Inter, 100% Bahasa Indonesia.
class DetailPerusahaanPage extends StatefulWidget {
  final CompanyModel? company;
  final VoidCallback? onBack;
  final Function(int)? onNavigateToTab;

  const DetailPerusahaanPage({
    super.key,
    this.company,
    this.onBack,
    this.onNavigateToTab,
  });

  @override
  State<DetailPerusahaanPage> createState() => _DetailPerusahaanPageState();
}

class _DetailPerusahaanPageState extends State<DetailPerusahaanPage> {
  late CompanyModel _company;
  bool _isLoading = false;
  bool _hasError = false;
  bool _isAboutExpanded = false;
  int _activeNavIndex = 2; // Default Tab: Perusahaan (Index 2)

  @override
  void initState() {
    super.initState();
    _initData();
    if (_company.id > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fetchCompanyDetail());
    }
  }

  Future<void> _fetchCompanyDetail() async {
    if (!mounted || _company.id <= 0) return;
    final auth = context.read<AuthProvider?>();
    final service = auth?.service ?? AuthService();
    final detail = await service.fetchCompanyDetail(_company.id, token: auth?.token);
    if (!mounted) return;
    if (detail != null) {
      setState(() {
        _company = detail;
        _isLoading = false;
      });
    }
  }

  void _initData() {
    if (widget.company != null) {
      _company = widget.company!;
    } else {
      // Default dummy data matching screenshot Bank Central Asia (BCA)
      final dummyList = CompanyModel.getDummyList();
      _company = dummyList.firstWhere(
        (c) => c.name.toLowerCase().contains('bca'),
        orElse: () => dummyList.first,
      );
    }
  }

  void _handleRefresh() {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    _fetchCompanyDetail().whenComplete(() {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  void _handleShare() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Tautan profil ${_company.name} berhasil disalin!',
          style: AppFonts.inter(fontSize: 13, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0B1F9E),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _handleOpenWebsite() {
    final url = _company.websiteUrl.trim();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          url.isNotEmpty
              ? 'Membuka website resmi: $url'
              : 'Website resmi perusahaan belum dicantumkan.',
          style: AppFonts.inter(fontSize: 13, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF2F5BEA),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _openJobDetail(CompanyJobItem job) {
    if (job.isClosed) return;

    if (job.rawJob != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DetailLowonganPage(
            lowongan: job.rawJob,
            onBack: () => Navigator.pop(context),
          ),
        ),
      );
      return;
    }

    final detailData = JobDetailData(
      bannerUrl: _company.name.toLowerCase().contains('bca')
          ? 'assets/images/bca_job_card.png'
          : 'assets/images/hiring_banner.jpg',
      companyLogo: 'assets/images/solu_logo.png',
      companyName: job.companyName,
      isVerified: _company.isVerified,
      jobTitle: job.title,
      address: '${job.city}, ${job.province}',
      jobType: job.employmentType,
      duration: '6 Bulan',
      workMode: job.workMode,
      salaryFormatted: 'Rp. 3.000.000 - 4.500.000',
      description:
          'Kami membuka kesempatan bagi talenta muda untuk bergabung dalam tim Software Engineering. Anda akan terlibat langsung dalam pembangunan komponen antarmuka sistem enterprise menggunakan standar modern front-end web stack.',
      skills: const ['Laravel', 'Next.js', 'Javascript', 'React', 'Vue.js', 'Figma', 'API'],
      responsibilities: const [
        'Menerjemahkan desain Figma dan wireframe menjadi kode HTML/CSS Tailwind yang responsif.',
        'Berkolaborasi dengan tim backend dan QA dalam integrasi RESTful API.',
        'Memelihara standar kualitas clean code dan dokumentasi komponen internal.',
      ],
      requirements: const [
        'Siswa aktif Kelas XII atau Alumni maksimal 1 tahun kelulusan.',
        'Memiliki portofolio mini web project yang pernah dikerjakan.',
        'Bersedia hadir tatap muka di kantor minimal 3 hari dalam seminggu.',
      ],
      contactName: 'Ibu Rahma',
      contactPhone: '+62 831 7281 9922',
      registrationUrl: 'https://solu.filantropi/internship',
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailLowonganPage(
          detailData: detailData,
          onBack: () => Navigator.pop(context),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF9FAFB),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: _isLoading
                    ? _buildSkeletonLoading()
                    : _hasError
                        ? _buildErrorState()
                        : _buildContent(),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomNavigationBar(),
      ),
    );
  }

  /// 1. App Bar (Chevron kiri, Judul 24px semibold di tengah, Ikon Share di kanan)
  Widget _buildAppBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () {
              if (widget.onBack != null) {
                widget.onBack!();
              } else {
                Navigator.maybePop(context);
              }
            },
            icon: const Icon(
              Icons.chevron_left_rounded,
              size: 32,
              color: Color(0xFF111827),
            ),
            splashRadius: 24,
            tooltip: 'Kembali',
          ),
          Expanded(
            child: Text(
              'Detail Perusahaan',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF111827),
              ),
            ),
          ),
          IconButton(
            onPressed: _handleShare,
            icon: const Icon(
              Icons.share_outlined,
              size: 24,
              color: Color(0xFF111827),
            ),
            splashRadius: 24,
            tooltip: 'Bagikan',
          ),
        ],
      ),
    );
  }

  /// Konten Utama Scrollable
  Widget _buildContent() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCompanyProfileCard(),
          const SizedBox(height: 20),
          _buildAboutCard(),
          const SizedBox(height: 24),
          _buildJobsSection(),
          const SizedBox(height: 28),
        ],
      ),
    );
  }

  /// 2. Kartu Profil Perusahaan
  Widget _buildCompanyProfileCard() {
    final jobsCount = _company.effectiveJobsCount;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris Atas: Logo, Nama, Industri, Verified Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCompanyLogoBox(_company.name, _company.logoTag, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            _company.name,
                            style: AppFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF111827),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (_company.isVerified) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.verified_rounded,
                            size: 20,
                            color: Color(0xFF2F5BEA),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _company.industry,
                      style: AppFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Baris Lokasi: Pin outline + Kota, Provinsi
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 16,
                color: Color(0xFF6B7280),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _company.locationFormatted,
                  style: AppFonts.inter(
                    fontSize: 13,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(
              color: Color(0xFFE5E7EB),
              thickness: 1,
              height: 1,
            ),
          ),

          // Baris Website Resmi + Tombol Kunjungi Website
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Website Resmi',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.inter(
                    fontSize: 14,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: InkWell(
                  onTap: _handleOpenWebsite,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0E7FF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            'Kunjungi Website',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF2563EB),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 13,
                          color: Color(0xFF2563EB),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Dua Kotak Statistik Berdampingan
          Row(
            children: [
              // Kotak 1: Jumlah Lowongan
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2F5BEA),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.work_rounded,
                          size: 19,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$jobsCount Lowongan',
                              style: AppFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF111827),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Tersedia Saat Ini',
                              style: AppFonts.inter(
                                fontSize: 12,
                                color: const Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (_company.isVerified) ...[
                const SizedBox(width: 12),
                // Kotak 2: Status Kemitraan (Hanya tampil jika is_verified = true)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2F5BEA),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.verified_user_rounded,
                            size: 19,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _company.partnerLabel,
                                style: AppFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF111827),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Terverifikasi Resmi',
                                style: AppFonts.inter(
                                  fontSize: 12,
                                  color: const Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  /// 3. Kartu "Tentang Perusahaan"
  Widget _buildAboutCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tentang Perusahaan',
            style: AppFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _company.about,
            style: AppFonts.inter(
              fontSize: 14,
              color: const Color(0xFF4B5563),
              height: 1.55,
            ),
            maxLines: _isAboutExpanded ? null : 6,
            overflow: _isAboutExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
          ),
          if (_company.about.length > 220) ...[
            const SizedBox(height: 8),
            InkWell(
              onTap: () {
                setState(() => _isAboutExpanded = !_isAboutExpanded);
              },
              child: Text(
                _isAboutExpanded ? 'Lebih Sedikit' : 'Selengkapnya',
                style: AppFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2F5BEA),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 4. Section "Lowongan Tersedia"
  Widget _buildJobsSection() {
    final jobs = _company.jobs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Lowongan Tersedia',
          style: AppFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 14),
        if (jobs.isEmpty)
          _buildEmptyJobsState()
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: jobs.length,
            separatorBuilder: (context, index) => const SizedBox(height: 14),
            itemBuilder: (context, index) => _buildJobCard(jobs[index]),
          ),
      ],
    );
  }

  /// Kartu Lowongan Satuan
  Widget _buildJobCard(CompanyJobItem job) {
    return InkWell(
      onTap: job.isClosed ? null : () => _openJobDetail(job),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: job.isClosed ? const Color(0xFFF3F4F6) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris Atas: Logo 44x44, Judul Posisi & Perusahaan
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCompanyLogoBox(job.companyName, job.companyLogoTag, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.title,
                        style: AppFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: job.isClosed ? const Color(0xFF9CA3AF) : const Color(0xFF111827),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        job.companyName,
                        style: AppFonts.inter(
                          fontSize: 13,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Baris Lokasi: Ikon biru outline + Lokasi
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 15,
                  color: Color(0xFF2F5BEA),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    job.locationFormatted,
                    style: AppFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Chip Pill Tipe Kerja (misal "Full Time ( On Site )")
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE0E7FF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                job.tagFormatted,
                style: AppFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2563EB),
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(
                color: Color(0xFFE5E7EB),
                thickness: 1,
                height: 1,
              ),
            ),

            // Baris Bawah: Ikon Kalender + Batas Tanggal | Link "Detail Posisi"
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 15,
                        color: Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Batas : ${job.deadline}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.inter(
                            fontSize: 13,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (job.isClosed)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Ditutup',
                      style: AppFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFDC2626),
                      ),
                    ),
                  )
                else
                  Text(
                    'Detail Posisi',
                    style: AppFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2563EB),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Empty State Lowongan
  Widget _buildEmptyJobsState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.work_off_outlined,
            size: 44,
            color: Color(0xFF9CA3AF),
          ),
          const SizedBox(height: 10),
          Text(
            'Belum ada lowongan tersedia saat ini',
            style: AppFonts.inter(
              fontSize: 14,
              color: const Color(0xFF6B7280),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Error State dengan Tombol "Coba Lagi"
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: Color(0xFFDC2626),
            ),
            const SizedBox(height: 12),
            Text(
              'Gagal memuat detail perusahaan',
              style: AppFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Silakan periksa koneksi internet Anda dan coba lagi.',
              style: AppFonts.inter(fontSize: 13, color: const Color(0xFF6B7280)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _handleRefresh,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0B1F9E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: Text(
                'Coba Lagi',
                style: AppFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Skeleton Loading View
  Widget _buildSkeletonLoading() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          // Skeleton Profil Card
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _skeletonBox(width: 56, height: 56, radius: 10),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _skeletonBox(width: 160, height: 18, radius: 4),
                        const SizedBox(height: 8),
                        _skeletonBox(width: 100, height: 14, radius: 4),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _skeletonBox(width: 140, height: 14, radius: 4),
                const Spacer(),
                Row(
                  children: [
                    Expanded(child: _skeletonBox(height: 60, radius: 8)),
                    const SizedBox(width: 12),
                    Expanded(child: _skeletonBox(height: 60, radius: 8)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Skeleton Tentang Card
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _skeletonBox(width: 140, height: 16, radius: 4),
                const SizedBox(height: 12),
                _skeletonBox(width: double.infinity, height: 12, radius: 4),
                const SizedBox(height: 6),
                _skeletonBox(width: double.infinity, height: 12, radius: 4),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Skeleton 3 Jobs
          ...List.generate(
            3,
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Container(
                height: 130,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _skeletonBox(width: 44, height: 44, radius: 8),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _skeletonBox(width: 180, height: 16, radius: 4),
                            const SizedBox(height: 6),
                            _skeletonBox(width: 110, height: 12, radius: 4),
                          ],
                        ),
                      ],
                    ),
                    const Spacer(),
                    _skeletonBox(width: double.infinity, height: 14, radius: 4),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _skeletonBox({double? width, required double height, required double radius}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  /// Helper Logo Perusahaan dengan Fallback Inisial
  Widget _buildCompanyLogoBox(String name, String? tag, {required double size}) {
    final lower = name.toLowerCase();
    String? assetPath;

    if (tag == 'bca' || lower.contains('bca')) {
      assetPath = 'assets/images/bca_logo_circle.png';
    } else if (tag == 'solu' || lower.contains('solu')) {
      assetPath = 'assets/images/company_card_sample.png';
    } else if (tag == 'rocketindo' || lower.contains('rocket')) {
      assetPath = 'assets/images/company_card_sample.png';
    } else if (tag == 'telkom' || lower.contains('telkom')) {
      assetPath = 'assets/images/telkom_logo.png';
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.18),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: assetPath != null
          ? Image.asset(
              assetPath,
              width: size * 0.85,
              height: size * 0.85,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => _buildFallbackInitials(name, size),
            )
          : _buildFallbackInitials(name, size),
    );
  }

  Widget _buildFallbackInitials(String name, double size) {
    final words = name.trim().split(RegExp(r'\s+'));
    String initials = '';
    if (words.isNotEmpty && words.first.isNotEmpty) {
      initials += words.first[0];
    }
    if (words.length > 1 && words[1].isNotEmpty) {
      initials += words[1][0];
    }
    if (initials.isEmpty) initials = 'CO';

    return Container(
      width: size,
      height: size,
      color: const Color(0xFFE0E7FF),
      alignment: Alignment.center,
      child: Text(
        initials.toUpperCase(),
        style: AppFonts.inter(
          fontSize: size * 0.38,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF0B1F9E),
        ),
      ),
    );
  }

  /// 5. Fixed Bottom Navigation Bar (5 Tab, Perusahaan Aktif)
  Widget _buildBottomNavigationBar() {
    const items = <_DetailNavTabItem>[
      _DetailNavTabItem(icon: Icons.home_outlined, label: 'Beranda'),
      _DetailNavTabItem(icon: Icons.explore_outlined, label: 'Lowongan'),
      _DetailNavTabItem(icon: Icons.business_outlined, label: 'Perusahaan'),
      _DetailNavTabItem(icon: Icons.assignment_turned_in_outlined, label: 'Tes Psikotes'),
      _DetailNavTabItem(icon: Icons.account_circle_outlined, label: 'Profil'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = _activeNavIndex == index;
              final color = isSelected ? const Color(0xFF0B1F9E) : const Color(0xFF8A8A8A);

              return Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() => _activeNavIndex = index);
                    if (widget.onNavigateToTab != null) {
                      widget.onNavigateToTab!(index);
                    } else if (index != 2) {
                      Navigator.maybePop(context);
                    }
                  },
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.icon,
                        size: 26,
                        color: color,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.label,
                        style: AppFonts.inter(
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _DetailNavTabItem {
  final IconData icon;
  final String label;

  const _DetailNavTabItem({
    required this.icon,
    required this.label,
  });
}

