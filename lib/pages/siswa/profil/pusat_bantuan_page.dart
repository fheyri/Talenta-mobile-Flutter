import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/app_fonts.dart';

/// Model FAQ Pusat Bantuan
class FaqItem {
  final String question;
  final String answer;
  bool isExpanded;

  FaqItem({
    required this.question,
    required this.answer,
    this.isExpanded = false,
  });
}

/// Halaman "Pusat Bantuan" (Menu Bantuan pada Profil Siswa)
/// Desain modern mobile portrait (iPhone 390x844), font Inter, 100% Bahasa Indonesia.
class PusatBantuanPage extends StatefulWidget {
  final VoidCallback? onBack;

  const PusatBantuanPage({
    super.key,
    this.onBack,
  });

  @override
  State<PusatBantuanPage> createState() => _PusatBantuanPageState();
}

class _PusatBantuanPageState extends State<PusatBantuanPage> {
  final TextEditingController _searchCtrl = TextEditingController();

  // Daftar FAQ sesuai Screenshot
  final List<FaqItem> _faqList = [
    FaqItem(
      question: 'Bagaimana cara Mengubah profil?',
      answer: 'Buka menu Profil di navigasi bawah, lalu klik tombol "Edit Profil" di bawah nama kamu. Di sana kamu bisa mengubah informasi pribadi, data sekolah, kontak, dan alamat, lalu tekan tombol "Simpan Perubahan".',
      isExpanded: false,
    ),
    FaqItem(
      question: 'Bagaimana cara Menyimpan Lowongan Kerja?',
      answer: 'Buka halaman Detail Lowongan Pekerjaan, lalu tekan ikon Simpan (Bookmark) untuk menyimpan lowongan yang kamu minati. Lowongan tersebut dapat dilihat kembali melalui menu Disimpan pada halaman Profil, sehingga kamu bisa mengakses informasi lowongan dengan lebih mudah saat ingin mempertimbangkan peluang karier tersebut.',
      isExpanded: true, // Default terbuka sesuai screenshot
    ),
    FaqItem(
      question: 'Bagaimana cara Mengikuti tes Kesiapan Kerja?',
      answer: 'Pilih tab "Tes Psikotes" di menu bawah. Pastikan saldo token kamu mencukupi (atau lakukan top-up melalui tombol "Beli Token"), kemudian pilih modul tes yang ingin dikerjakan dan klik "Mulai Sekarang".',
      isExpanded: false,
    ),
    FaqItem(
      question: 'Bagaimana cara Melihat kembali lamaran yang telah dikirim?',
      answer: 'Buka halaman Profil kamu, kemudian pilih menu "Riwayat" pada section Karier. Di sana akan ditampilkan seluruh daftar lowongan yang telah kamu lamar beserta status seleksi terkininya.',
      isExpanded: false,
    ),
  ];

  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openWhatsApp() async {
    final uri = Uri.parse(
      'https://wa.me/628997440330?text=Halo%20Admin%20BKK%20Talenta,%20saya%20membutuhkan%20bantuan.',
    );
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        _showWhatsAppFallback();
      }
    } catch (_) {
      _showWhatsAppFallback();
    }
  }

  void _showWhatsAppFallback() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Membuka layanan WhatsApp Admin BKK: 08997440330',
          style: AppFonts.inter(fontSize: 13, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF059669),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredFaqs = _faqList.where((f) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return f.question.toLowerCase().contains(q) || f.answer.toLowerCase().contains(q);
    }).toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
              children: [
                // 1. Soft Blue Gradient di bagian atas
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 200,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFFE5F0FF),
                          Color(0xFFF2F7FE),
                          Colors.white,
                        ],
                      ),
                    ),
                  ),
                ),

                // 2. Konten Halaman
                SafeArea(
                  child: Column(
                    children: [
                      // Header App Bar (Tombol Kembali di Kiri, Judul di Tengah)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Tombol Kembali
                            InkWell(
                              onTap: () {
                                if (widget.onBack != null) {
                                  widget.onBack!();
                                } else {
                                  Navigator.of(context).pop();
                                }
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.03),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.chevron_left_rounded,
                                  color: Color(0xFF0A2090),
                                  size: 26,
                                ),
                              ),
                            ),

                            // Judul App Bar
                            Text(
                              'Pusat Bantuan',
                              style: AppFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF0A2090),
                              ),
                            ),

                            // Penyeimbang kanan
                            const SizedBox(width: 40),
                          ],
                        ),
                      ),

                      // Konten Scrollable
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 16),

                              // Judul Hero: Ada yang ingin ditanyakan?
                              Text(
                                'Ada yang ingin ditanyakan?',
                                style: AppFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Temukan jawaban untuk pertanyaan seputar penggunaan TALENTA',
                                style: AppFonts.inter(
                                  fontSize: 13,
                                  color: const Color(0xFF6B7280),
                                ),
                              ),

                              const SizedBox(height: 16),

                              // Search Bar Bantuan
                              Container(
                                height: 46,
                                decoration: BoxDecoration(
                                  color: Colors.white,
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
                                child: TextField(
                                  controller: _searchCtrl,
                                  onChanged: (val) {
                                    setState(() => _searchQuery = val.trim());
                                  },
                                  style: AppFonts.inter(fontSize: 13.5),
                                  decoration: InputDecoration(
                                    hintText: 'Cari Bantuan....',
                                    hintStyle: AppFonts.inter(
                                      fontSize: 13.5,
                                      color: const Color(0xFF9CA3AF),
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.search_rounded,
                                      color: Color(0xFF0A2090),
                                      size: 20,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 24),

                              // Section: "Pertanyaan yang Sering Diajukan"
                              Text(
                                'Pertanyaan yang Sering Diajukan',
                                style: AppFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF111827),
                                ),
                              ),

                              const SizedBox(height: 14),

                              // Daftar Accordion FAQ
                              if (filteredFaqs.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 24),
                                  child: Center(
                                    child: Text(
                                      'Pertanyaan tidak ditemukan.',
                                      style: AppFonts.inter(fontSize: 13.5, color: const Color(0xFF9CA3AF)),
                                    ),
                                  ),
                                )
                              else
                                Column(
                                  children: filteredFaqs
                                      .map((faq) => Padding(
                                            padding: const EdgeInsets.only(bottom: 12),
                                            child: _buildFaqAccordionCard(faq),
                                          ))
                                      .toList(),
                                ),

                              const SizedBox(height: 24),

                              // Box: "Masih membutuhkan bantuan?"
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 2),
                                    child: Icon(
                                      Icons.help_outline_rounded,
                                      color: Color(0xFF0A2090),
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Masih membutuhkan bantuan?',
                                          style: AppFonts.inter(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF111827),
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          'Hubungi admin BKK jika mengalami kendala yang belum terjawab.',
                                          style: AppFonts.inter(
                                            fontSize: 12.5,
                                            color: const Color(0xFF6B7280),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 18),

                              // Tombol Emerald Green "Hubungi Via Whatsapp"
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton.icon(
                                  onPressed: _openWhatsApp,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF059669), // Emerald Green
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                  ),
                                  icon: const Icon(Icons.chat_bubble_rounded, size: 18, color: Colors.white),
                                  label: Text(
                                    'Hubungi Via Whatsapp',
                                    style: AppFonts.inter(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
      ),
    );
  }

  /// Kartu Accordion FAQ dengan Border Biru Sesuai Desain
  Widget _buildFaqAccordionCard(FaqItem faq) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFF2563EB), // Outline Biru Sesuai Mockup
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Pertanyaan
          InkWell(
            onTap: () {
              setState(() => faq.isExpanded = !faq.isExpanded);
            },
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      faq.question,
                      style: AppFonts.inter(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF111827),
                      ),
                    ),
                  ),
                  Icon(
                    faq.isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    color: const Color(0xFF2563EB),
                    size: 22,
                  ),
                ],
              ),
            ),
          ),

          // Konten Jawaban jika Expanded
          if (faq.isExpanded) ...[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: Divider(height: 1, color: Color(0xFFE5E7EB), thickness: 1),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              child: Text(
                faq.answer,
                style: AppFonts.inter(
                  fontSize: 12,
                  color: const Color(0xFF4B5563),
                  height: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

