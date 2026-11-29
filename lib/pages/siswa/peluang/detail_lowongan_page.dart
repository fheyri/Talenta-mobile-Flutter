import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_fonts.dart';
import '../../../models/job_detail_data.dart';
import '../../../models/lowongan_model.dart';

/// Halaman Detail Lowongan TALENTA (Ukuran layar iPhone 390x844 portrait)
/// Gaya modern, bersih, profesional, 100% berbahasa Indonesia.
class DetailLowonganPage extends StatefulWidget {
  final LowonganModel? lowongan;
  final JobDetailData? detailData;
  final VoidCallback? onBack;

  const DetailLowonganPage({
    super.key,
    this.lowongan,
    this.detailData,
    this.onBack,
  });

  @override
  State<DetailLowonganPage> createState() => _DetailLowonganPageState();
}

class _DetailLowonganPageState extends State<DetailLowonganPage> {
  late JobDetailData _data;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  void _initData() {
    if (widget.detailData != null) {
      _data = widget.detailData!;
    } else if (widget.lowongan != null) {
      final item = widget.lowongan!;
      final isSolu = item.namaPerusahaan.toLowerCase().contains('solu');
      final isBca = item.namaPerusahaan.toLowerCase().contains('bca');
      final isTelkom = item.namaPerusahaan.toLowerCase().contains('telkom');

      final defaultBanner = isBca
          ? 'assets/images/bca_job_card.png'
          : (isTelkom
              ? 'assets/images/poster_lowongan.png'
              : 'assets/images/hiring_banner.jpg');

      final parsedKualifikasi = (item.kualifikasi ?? '')
          .split(RegExp(r'\r?\n'))
          .map((e) => e.replaceFirst(RegExp(r'^[•\-\*]\s*'), '').trim())
          .where((e) => e.isNotEmpty)
          .toList();

      _data = JobDetailData(
        bannerUrl: (item.posterUrl != null && item.posterUrl!.isNotEmpty)
            ? item.posterUrl
            : defaultBanner,
        companyLogo: isBca
            ? 'assets/images/bca_logo_circle.png'
            : (isTelkom
                ? 'assets/images/telkom_logo.png'
                : 'assets/images/solu_logo.png'),
        logoTag: isBca ? 'bca' : (isTelkom ? 'telkom' : 'solu'),
        companyName: item.namaPerusahaan.isNotEmpty
            ? item.namaPerusahaan
            : 'PT Solu Filantropi',
        isVerified: item.isVerified,
        jobTitle: item.judul.isNotEmpty
            ? (item.judul.contains('(')
                ? item.judul.replaceAll('(', '(\n')
                : item.judul)
            : 'Front End Developer (\nInternship )',
        address: item.lokasi.isNotEmpty
            ? item.lokasi
            : 'Jl. Kav. Polri Blok G. 49, Jagakarsa, Kota Jakarta Selatan',
        jobType: item.tipe.isNotEmpty ? item.tipe : 'Internship',
        duration: item.durasi.isNotEmpty ? item.durasi : '6-8 Bulan',
        workMode: 'On Site',
        salaryFormatted: isSolu
            ? 'Rp. 1.000.000 - 1.500.000'
            : (item.gaji.isNotEmpty
                ? item.gaji
                : 'Rp. 1.000.000 - 1.500.000'),
        description: (item.deskripsi != null && item.deskripsi!.trim().isNotEmpty)
            ? item.deskripsi!.trim()
            : 'Kami membuka kesempatan bagi talenta muda SMK Negeri 1 Cibinong untuk bergabung dalam tim Software Engineering ${item.namaPerusahaan.isNotEmpty ? item.namaPerusahaan : "PT Solu Filantropi"}.',
        skills: item.tags.isNotEmpty
            ? item.tags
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
        responsibilities: const [
          'Menerjemahkan desain dan kebutuhan produk menjadi implementasi kerja yang rapi.',
          'Berkolaborasi dengan tim dalam pengembangan dan pengujian sistem.',
          'Memelihara standar kualitas kerja dan dokumentasi internal.',
        ],
        requirements: parsedKualifikasi.isNotEmpty
            ? parsedKualifikasi
            : const [
                'Siswa aktif Kelas XII atau Alumni maksimal 1 tahun kelulusan.',
                'Memiliki portofolio project yang pernah dikerjakan di sekolah.',
                'Bersedia mengikuti jadwal kerja sesuai ketentuan perusahaan.',
              ],
        contactName: (item.kontakHrNama != null && item.kontakHrNama!.trim().isNotEmpty)
            ? item.kontakHrNama!.trim()
            : 'Ibu Rahma',
        contactPhone: (item.kontakHrTelp != null && item.kontakHrTelp!.trim().isNotEmpty)
            ? item.kontakHrTelp!.trim()
            : '+62 831 7281 9922',
        registrationUrl: (item.applyUrl != null && item.applyUrl!.trim().isNotEmpty)
            ? item.applyUrl!.trim()
            : 'https://talenta.smkn1cibinong.sch.id',
      );
    } else {
      _data = JobDetailData.getDummySolu();
    }
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  /// Buka poster lowongan layar penuh: bisa di-scroll ke bawah dan di-zoom.
  void _openPosterViewer() {
    final url = _data.bannerUrl;
    if (url == null || url.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _PosterViewerPage(
          imageBuilder: (fit) => _buildImageWidget(url, fit: fit),
          title: _data.jobTitle.replaceAll('\n', ' '),
        ),
      ),
    );
  }

  void _handleShare() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Tautan lowongan disalin ke papan klip!',
          style: AppFonts.inter(fontSize: 13, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E2A8A),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openWhatsApp() {
    final cleanPhone = _data.contactPhone.replaceAll(RegExp(r'[^0-9]'), '');
    final waUrl = 'https://wa.me/$cleanPhone';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Membuka WhatsApp: $waUrl',
          style: AppFonts.inter(fontSize: 13, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF16A34A),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openRegistration() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Membuka pendaftaran: ${_data.registrationUrl}',
          style: AppFonts.inter(fontSize: 13, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E2A8A),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: _isLoading ? _buildSkeletonView() : _buildContentView(),
      ),
    );
  }

  Widget _buildContentView() {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Stack(
      children: [
        // Konten Scrollable
        Positioned.fill(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header Banner Lowongan (Rasio ~16:9)
                _buildHeaderBanner(topPadding),

                // Sheet Putih yang Menimpa Banner (dengan margin negatif di stack)
                Transform.translate(
                  offset: const Offset(0, -32),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 2. Identitas Lowongan: Logo Lingkaran 96px + Info Perusahaan & Judul
                        _buildIdentitySection(),

                        const SizedBox(height: 24),

                        // 3. Info Ringkas (3 baris dengan ikon outline di kiri)
                        _buildQuickInfoSection(),

                        const SizedBox(height: 28),

                        // 4. Section "Deskripsi Pekerjaan"
                        _buildSectionTitle('Deskripsi Pekerjaan'),
                        const SizedBox(height: 8),
                        Text(
                          _data.description,
                          style: AppFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF374151),
                            height: 1.55,
                          ),
                        ),

                        const SizedBox(height: 28),

                        // 5. Section "Skill / Keahlian" (Chip Navy #1E2A8A, Teks Putih)
                        _buildSectionTitle('Skill / Keahlian'),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 10,
                          children: _data.skills.map((skill) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E2A8A),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Text(
                                skill,
                                style: AppFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 28),

                        // 6. Section "Tanggung Jawab" (Bullet point lega)
                        _buildSectionTitle('Tanggung Jawab'),
                        const SizedBox(height: 10),
                        ..._data.responsibilities.map((item) => _buildBulletItem(item)),

                        const SizedBox(height: 28),

                        // 7. Section "Persyaratan Khusus" (Bullet point hanging indent)
                        _buildSectionTitle('Persyaratan Khusus'),
                        const SizedBox(height: 10),
                        ..._data.requirements.map((item) => _buildBulletItem(item)),

                        const SizedBox(height: 28),

                        // 8. Section "Informasi Pendaftaran" & Tombol WhatsApp
                        _buildRegistrationSection(),

                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // 9. Sticky Bottom Bar ("Daftar Sekarang ➔]")
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _buildStickyBottomBar(),
        ),
      ],
    );
  }

  // 1. Header Banner dengan Tombol Bulat Putih di Kiri & Kanan Atas
  Widget _buildHeaderBanner(double topPadding) {
    return SizedBox(
      width: double.infinity,
      height: 240 + topPadding * 0.5,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Gambar Banner
          if (_data.bannerUrl != null && _data.bannerUrl!.isNotEmpty)
            GestureDetector(
              onTap: _openPosterViewer,
              child: _buildImageWidget(_data.bannerUrl!, fit: BoxFit.cover),
            )
          else
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0F172A),
                    Color(0xFF1E3A8A),
                  ],
                ),
              ),
              child: const Center(
                child: Icon(Icons.business_center_rounded, size: 48, color: Colors.white54),
              ),
            ),

          // Gradient Overlay lembut di bagian atas banner agar tombol kontras
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 90,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.35),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Tombol Bulat Putih Kembali & Share
          Positioned(
            top: topPadding > 0 ? topPadding + 6 : 24,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Tombol Kembali
                _buildCircleActionButton(
                  icon: Icons.arrow_back,
                  onTap: _handleBack,
                ),
                // Tombol Share
                _buildCircleActionButton(
                  icon: Icons.ios_share_rounded,
                  onTap: _handleShare,
                ),
              ],
            ),
          ),

          if (_data.bannerUrl != null && _data.bannerUrl!.isNotEmpty)
            Positioned(
              right: 16,
              bottom: 42,
              child: GestureDetector(
                onTap: _openPosterViewer,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.62),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.28),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.fullscreen_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Lihat Poster',
                        style: AppFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCircleActionButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.18),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Icon(
            icon,
            size: 22,
            color: const Color(0xFF111827),
          ),
        ),
      ),
    );
  }

  // 2. Identitas Lowongan (Logo Lingkaran ±96px + Info)
  Widget _buildIdentitySection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Logo Perusahaan Lingkaran Putih (96x96)
        Container(
          width: 96,
          height: 96,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 18,
                spreadRadius: 2,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: _buildCompanyLogo(),
          ),
        ),

        const SizedBox(width: 16),

        // Sisi Kanan: Nama Perusahaan + Verified, Judul Posisi
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nama Perusahaan + Ikon Centang Biru
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        _data.companyName,
                        style: AppFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF111827),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_data.isVerified) ...[
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.verified_rounded,
                        size: 16,
                        color: Color(0xFF2563EB),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 6),

                // Judul Posisi (Maksimal 2 baris, font lebih besar, medium)
                Text(
                  _data.jobTitle,
                  style: AppFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF111827),
                    height: 1.25,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompanyLogo() {
    if (_data.companyLogo != null && _data.companyLogo!.isNotEmpty) {
      return _buildImageWidget(_data.companyLogo!, fit: BoxFit.contain);
    }
    final label = _data.logoTag?.toUpperCase() ??
        (_data.companyName.isNotEmpty ? _data.companyName[0] : 'S');
    return Text(
      label,
      style: AppFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: const Color(0xFF1E2A8A),
      ),
    );
  }

  // 3. Info Ringkas (3 baris dengan ikon outline di kiri)
  Widget _buildQuickInfoSection() {
    final workModeInfo = '${_data.jobType} ${_data.duration} • ${_data.workMode}';

    return Column(
      children: [
        _buildInfoRow(
          icon: Icons.location_on_outlined,
          text: _data.address,
        ),
        const SizedBox(height: 12),
        _buildInfoRow(
          icon: Icons.apartment_outlined,
          text: workModeInfo,
        ),
        const SizedBox(height: 12),
        _buildInfoRow(
          icon: Icons.account_balance_wallet_outlined,
          text: _data.salaryFormatted,
        ),
      ],
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String text,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            icon,
            size: 20,
            color: const Color(0xFF374151),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: AppFonts.inter(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF1F2937),
              height: 1.4,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // Helper Judul Section
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppFonts.inter(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF111827),
      ),
    );
  }

  // Helper Bullet Point Hanging
  Widget _buildBulletItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: AppFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF111827),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              style: AppFonts.inter(
                fontSize: 13.5,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF374151),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 8. Section "Informasi Pendaftaran" & Tombol WhatsApp
  Widget _buildRegistrationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Informasi Pendaftaran'),
        const SizedBox(height: 14),

        // Tiga baris dengan ikon: nama kontak, telepon, link
        _buildContactRow(
          icon: Icons.person_outline_rounded,
          text: _data.contactName,
        ),
        const SizedBox(height: 10),
        _buildContactRow(
          icon: Icons.phone_outlined,
          text: _data.contactPhone,
        ),
        const SizedBox(height: 10),
        _buildContactRow(
          icon: Icons.language_rounded,
          text: _data.registrationUrl,
        ),

        const SizedBox(height: 20),

        // Tombol Hijau Full Width "Hubungi Via Whatsapp" (#16A34A)
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: _openWhatsApp,
            icon: const Icon(Icons.chat_bubble_rounded, size: 18, color: Colors.white),
            label: Text(
              'Hubungi Via Whatsapp',
              style: AppFonts.inter(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContactRow({
    required IconData icon,
    required String text,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: const Color(0xFF374151),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: AppFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF1F2937),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // 9. Sticky Bottom Bar ("Daftar Sekarang ➔]")
  Widget _buildStickyBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(
            color: Color(0xFFE5E7EB),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _openRegistration,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0A2090),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Daftar Sekarang',
                    style: AppFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.login_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Helper Gambar dengan Fallback Otomatis (Network / Asset)
  Widget _buildImageWidget(String path, {BoxFit fit = BoxFit.cover}) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        fit: fit,
        errorBuilder: (_, __, ___) => _buildFallbackImage(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            color: const Color(0xFFF1F5F9),
            child: const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
      );
    }
    return Image.asset(
      path,
      fit: fit,
      errorBuilder: (_, __, ___) => _buildFallbackImage(),
    );
  }

  Widget _buildFallbackImage() {
    return Container(
      color: const Color(0xFFF1F5F9),
      child: const Center(
        child: Icon(Icons.image_not_supported_outlined, color: Colors.grey, size: 28),
      ),
    );
  }

  // State Loading Skeleton
  Widget _buildSkeletonView() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE5E7EB),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(height: 14, width: 120, color: const Color(0xFFE5E7EB)),
                      const SizedBox(height: 8),
                      Container(height: 18, width: 180, color: const Color(0xFFE5E7EB)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(height: 14, width: 220, color: const Color(0xFFE5E7EB)),
            const SizedBox(height: 12),
            Container(height: 14, width: 160, color: const Color(0xFFE5E7EB)),
            const SizedBox(height: 28),
            Container(height: 18, width: 150, color: const Color(0xFFE5E7EB)),
            const SizedBox(height: 12),
            Container(height: 80, width: double.infinity, color: const Color(0xFFF3F4F6)),
          ],
        ),
      ),
    );
  }
}


/// Penampil poster layar penuh. Poster dibuat selebar layar sehingga poster
/// yang tinggi bisa di-scroll ke bawah dengan lancar; cubit dua jari untuk zoom.
class _PosterViewerPage extends StatefulWidget {
  const _PosterViewerPage({required this.imageBuilder, required this.title});

  final Widget Function(BoxFit fit) imageBuilder;
  final String title;

  @override
  State<_PosterViewerPage> createState() => _PosterViewerPageState();
}

class _PosterViewerPageState extends State<_PosterViewerPage> {
  final TransformationController _transformController =
      TransformationController();
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    _transformController.addListener(_onTransformChanged);
  }

  void _onTransformChanged() {
    final scale = _transformController.value.getMaxScaleOnAxis();
    final zoomed = scale > 1.02;
    if (zoomed != _isZoomed && mounted) {
      setState(() => _isZoomed = zoomed);
    }
  }

  void _resetZoom() {
    _transformController.value = Matrix4.identity();
  }

  @override
  void dispose() {
    _transformController.removeListener(_onTransformChanged);
    _transformController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        actions: [
          if (_isZoomed)
            IconButton(
              onPressed: _resetZoom,
              tooltip: 'Reset Zoom',
              icon: const Icon(Icons.zoom_out_map_rounded, color: Colors.white),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: GestureDetector(
                onDoubleTap: _isZoomed ? _resetZoom : null,
                child: InteractiveViewer(
                  transformationController: _transformController,
                  minScale: 1,
                  maxScale: 4,
                  panEnabled: _isZoomed,
                  scaleEnabled: true,
                  child: SingleChildScrollView(
                    physics: _isZoomed
                        ? const NeverScrollableScrollPhysics()
                        : const BouncingScrollPhysics(),
                    child: SizedBox(
                      width: double.infinity,
                      child: widget.imageBuilder(BoxFit.fitWidth),
                    ),
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.black.withOpacity(0.85),
              child: Text(
                _isZoomed
                    ? 'Geser untuk melihat area poster • Ketuk 2x untuk reset'
                    : 'Scroll ke bawah untuk melihat poster • Cubit untuk zoom',
                textAlign: TextAlign.center,
                style: AppFonts.inter(
                  fontSize: 11.5,
                  color: Colors.white70,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
