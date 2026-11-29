import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_fonts.dart';

/// Model Pengalaman PKL (Praktek Kerja Lapangan / Magang)
class PklExperienceItem {
  final String id;
  String title;
  String company;
  String startDate;
  String endDate;
  List<String> skills;
  String? logoUrl;

  PklExperienceItem({
    required this.id,
    required this.title,
    required this.company,
    required this.startDate,
    required this.endDate,
    required this.skills,
    this.logoUrl,
  });

  String get dateRange => '$startDate - $endDate';
}

/// Model Proyek
class ProjectItem {
  final String id;
  String title;
  String members;
  String year;
  List<String> skills;
  String? logoUrl;

  ProjectItem({
    required this.id,
    required this.title,
    required this.members,
    required this.year,
    required this.skills,
    this.logoUrl,
  });

  String get subtitle => '$members | $year';
}

/// Halaman "Proyek & PKL"
/// Desain modern mobile portrait (iPhone 390x844), font Inter, 100% Bahasa Indonesia.
class ProyekPklPage extends StatefulWidget {
  final VoidCallback? onBack;

  const ProyekPklPage({
    super.key,
    this.onBack,
  });

  @override
  State<ProyekPklPage> createState() => _ProyekPklPageState();
}

class _ProyekPklPageState extends State<ProyekPklPage> {
  // 1. Data Dummy Pengalaman PKL sesuai Screenshot
  final List<PklExperienceItem> _pklList = [
    PklExperienceItem(
      id: 'pkl_1',
      title: 'Digital Marketing Internship',
      company: 'PT Solu Filantropi Teknologi',
      startDate: '6 Jul 2026',
      endDate: '6 Jul 2027',
      skills: ['UI/UX Design', 'Front-End Developer', 'UI/UX Design'],
    ),
  ];

  // 2. Data Dummy Proyek sesuai Screenshot
  final List<ProjectItem> _projectList = [
    ProjectItem(
      id: 'proj_1',
      title: 'Sistem Informasi Pengembangan Karier Siswa dan Alumni Berbasis Mobile dan Web (TALENTA)',
      members: '3 Anggota',
      year: '2026',
      skills: ['UI/UX Design', 'Front-End Developer', 'UI/UX Design'],
    ),
  ];

  // ================= MODAL TAMBAH / UBAH PKL =================
  void _showAddOrEditPklDialog({PklExperienceItem? item}) {
    final titleCtrl = TextEditingController(text: item?.title ?? '');
    final companyCtrl = TextEditingController(text: item?.company ?? '');
    final startCtrl = TextEditingController(text: item?.startDate ?? '6 Jul 2026');
    final endCtrl = TextEditingController(text: item?.endDate ?? '6 Jul 2027');
    final skillsCtrl = TextEditingController(text: item?.skills.join(', ') ?? 'UI/UX Design, Front-End Developer');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          item == null ? 'Tambah Pengalaman PKL' : 'Ubah Pengalaman PKL',
          style: AppFonts.inter(fontSize: 17, fontWeight: FontWeight.bold, color: const Color(0xFF111827)),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDialogField('Posisi / Peran Magang', titleCtrl, 'Contoh: Digital Marketing Internship'),
              const SizedBox(height: 12),
              _buildDialogField('Nama Perusahaan / Instansi', companyCtrl, 'Contoh: PT Solu Filantropi Teknologi'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildDialogField('Tanggal Mulai', startCtrl, '6 Jul 2026')),
                  const SizedBox(width: 8),
                  Expanded(child: _buildDialogField('Tanggal Selesai', endCtrl, '6 Jul 2027')),
                ],
              ),
              const SizedBox(height: 12),
              _buildDialogField('Keahlian (pisahkan dengan koma)', skillsCtrl, 'UI/UX Design, Front-End'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: AppFonts.inter(color: const Color(0xFF6B7280), fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () {
              final title = titleCtrl.text.trim();
              final company = companyCtrl.text.trim();
              if (title.isNotEmpty && company.isNotEmpty) {
                final skills = skillsCtrl.text
                    .split(',')
                    .map((s) => s.trim())
                    .where((s) => s.isNotEmpty)
                    .toList();

                setState(() {
                  if (item != null) {
                    item.title = title;
                    item.company = company;
                    item.startDate = startCtrl.text.trim();
                    item.endDate = endCtrl.text.trim();
                    item.skills = skills.isNotEmpty ? skills : ['UI/UX Design'];
                  } else {
                    _pklList.add(
                      PklExperienceItem(
                        id: 'pkl_${DateTime.now().millisecondsSinceEpoch}',
                        title: title,
                        company: company,
                        startDate: startCtrl.text.trim(),
                        endDate: endCtrl.text.trim(),
                        skills: skills.isNotEmpty ? skills : ['UI/UX Design'],
                      ),
                    );
                  }
                });
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A2090),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(item == null ? 'Tambah' : 'Simpan', style: AppFonts.inter(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ================= MODAL TAMBAH / UBAH PROYEK =================
  void _showAddOrEditProjectDialog({ProjectItem? item}) {
    final titleCtrl = TextEditingController(text: item?.title ?? '');
    final membersCtrl = TextEditingController(text: item?.members ?? '3 Anggota');
    final yearCtrl = TextEditingController(text: item?.year ?? '2026');
    final skillsCtrl = TextEditingController(text: item?.skills.join(', ') ?? 'UI/UX Design, Front-End Developer');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          item == null ? 'Tambah Proyek' : 'Ubah Proyek',
          style: AppFonts.inter(fontSize: 17, fontWeight: FontWeight.bold, color: const Color(0xFF111827)),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDialogField('Nama Proyek', titleCtrl, 'Contoh: Sistem Informasi TALENTA'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildDialogField('Jumlah Anggota', membersCtrl, '3 Anggota')),
                  const SizedBox(width: 8),
                  Expanded(child: _buildDialogField('Tahun', yearCtrl, '2026', keyboardType: TextInputType.number)),
                ],
              ),
              const SizedBox(height: 12),
              _buildDialogField('Keahlian (pisahkan dengan koma)', skillsCtrl, 'UI/UX Design, Front-End'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: AppFonts.inter(color: const Color(0xFF6B7280), fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () {
              final title = titleCtrl.text.trim();
              if (title.isNotEmpty) {
                final skills = skillsCtrl.text
                    .split(',')
                    .map((s) => s.trim())
                    .where((s) => s.isNotEmpty)
                    .toList();

                setState(() {
                  if (item != null) {
                    item.title = title;
                    item.members = membersCtrl.text.trim();
                    item.year = yearCtrl.text.trim();
                    item.skills = skills.isNotEmpty ? skills : ['UI/UX Design'];
                  } else {
                    _projectList.add(
                      ProjectItem(
                        id: 'proj_${DateTime.now().millisecondsSinceEpoch}',
                        title: title,
                        members: membersCtrl.text.trim().isNotEmpty ? membersCtrl.text.trim() : '1 Anggota',
                        year: yearCtrl.text.trim().isNotEmpty ? yearCtrl.text.trim() : '2026',
                        skills: skills.isNotEmpty ? skills : ['UI/UX Design'],
                      ),
                    );
                  }
                });
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A2090),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(item == null ? 'Tambah' : 'Simpan', style: AppFonts.inter(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogField(String label, TextEditingController controller, String placeholder, {TextInputType keyboardType = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: const Color(0xFF374151)),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: AppFonts.inter(fontSize: 13.5),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: AppFonts.inter(fontSize: 12.5, color: const Color(0xFF9CA3AF)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF0A2090), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  void _confirmDeletePkl(PklExperienceItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Hapus Pengalaman PKL?', style: AppFonts.inter(fontSize: 17, fontWeight: FontWeight.bold)),
        content: Text('Apakah kamu yakin ingin menghapus "${item.title}"?', style: AppFonts.inter(fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              setState(() => _pklList.removeWhere((p) => p.id == item.id));
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), foregroundColor: Colors.white),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteProject(ProjectItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Hapus Proyek?', style: AppFonts.inter(fontSize: 17, fontWeight: FontWeight.bold)),
        content: Text('Apakah kamu yakin ingin menghapus "${item.title}"?', style: AppFonts.inter(fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              setState(() => _projectList.removeWhere((p) => p.id == item.id));
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), foregroundColor: Colors.white),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showDetailSheet({required String title, required String subtitle, required List<String> tags}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(color: const Color(0xFFD1D5DB), borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            Text(title, style: AppFonts.inter(fontSize: 17, fontWeight: FontWeight.bold, color: const Color(0xFF111827))),
            const SizedBox(height: 6),
            Text(subtitle, style: AppFonts.inter(fontSize: 13.5, color: const Color(0xFF4B5563))),
            const SizedBox(height: 16),
            Text('Keahlian Terkait:', style: AppFonts.inter(fontSize: 12.5, fontWeight: FontWeight.bold, color: const Color(0xFF111827))),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: tags.map((t) => _buildTagChip(t)).toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A2090),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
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
        backgroundColor: Colors.white,
        body: Stack(
              children: [
                // 1. Gradien halus biru di atas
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
                            Text(
                              'Proyek & PKL',
                              style: AppFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF0A2090),
                              ),
                            ),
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

                              // ================= SECTION 1: Pengalaman PKL =================
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Pengalaman PKL',
                                          style: AppFonts.inter(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF111827),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Pengalaman PKL yang kamu miliki',
                                          style: AppFonts.inter(
                                            fontSize: 13,
                                            color: const Color(0xFF6B7280),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _buildAddPillButton(
                                    label: '+ Tambah',
                                    onTap: () => _showAddOrEditPklDialog(),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 14),

                              if (_pklList.isEmpty)
                                _buildEmptyNotice('Belum ada pengalaman PKL yang ditambahkan.')
                              else
                                Column(
                                  children: _pklList.map((item) => Padding(
                                    padding: const EdgeInsets.only(bottom: 14),
                                    child: _buildPklCard(item),
                                  )).toList(),
                                ),

                              const SizedBox(height: 28),

                              // ================= SECTION 2: Proyek =================
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Proyek',
                                          style: AppFonts.inter(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF111827),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Proyek yang pernah dibuat',
                                          style: AppFonts.inter(
                                            fontSize: 13,
                                            color: const Color(0xFF6B7280),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _buildAddPillButton(
                                    label: '+ Tambah',
                                    onTap: () => _showAddOrEditProjectDialog(),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 14),

                              if (_projectList.isEmpty)
                                _buildEmptyNotice('Belum ada proyek yang ditambahkan.')
                              else
                                Column(
                                  children: _projectList.map((item) => Padding(
                                    padding: const EdgeInsets.only(bottom: 14),
                                    child: _buildProjectCard(item),
                                  )).toList(),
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

  Widget _buildEmptyNotice(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Center(
        child: Text(text, style: AppFonts.inter(fontSize: 13, color: const Color(0xFF9CA3AF))),
      ),
    );
  }

  Widget _buildAddPillButton({required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF0A2090),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: AppFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
        ),
      ),
    );
  }

  /// Kartu Pengalaman PKL Sesuai Screenshot
  Widget _buildPklCard(PklExperienceItem item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris Atas: Kotak Rounded + Title/Company + Date Badge Pill Navy
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kotak Rounded Placeholder Logo
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
                ),
              ),
              const SizedBox(width: 12),

              // Title & Perusahaan
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: AppFonts.inter(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF111827),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.company,
                      style: AppFonts.inter(
                        fontSize: 12.5,
                        color: const Color(0xFF4B5563),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Badge Pill Navy Kalender
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A2090),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_today_outlined, color: Colors.white, size: 11),
                    const SizedBox(width: 5),
                    Text(
                      item.dateRange,
                      style: AppFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Baris Bawah: Chip Tag Keahlian (Kiri) & 3 Tombol Aksi (Kanan)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Tag Chips
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: item.skills.map((s) => _buildTagChip(s)).toList(),
                ),
              ),

              const SizedBox(width: 8),

              // 3 Tombol Aksi Kanan (Lihat, Edit, Hapus)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildSmallActionButton(
                    icon: Icons.description_outlined,
                    color: const Color(0xFF6B7280),
                    onTap: () => _showDetailSheet(
                      title: item.title,
                      subtitle: '${item.company} (${item.dateRange})',
                      tags: item.skills,
                    ),
                  ),
                  const SizedBox(width: 6),
                  _buildSmallActionButton(
                    icon: Icons.edit_outlined,
                    color: const Color(0xFF6B7280),
                    onTap: () => _showAddOrEditPklDialog(item: item),
                  ),
                  const SizedBox(width: 6),
                  _buildSmallActionButton(
                    icon: Icons.delete_outline_rounded,
                    color: const Color(0xFFEF4444),
                    onTap: () => _confirmDeletePkl(item),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Kartu Proyek Sesuai Screenshot
  Widget _buildProjectCard(ProjectItem item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris Atas: Kotak Rounded + Title + Anggota/Tahun
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kotak Rounded Placeholder Logo
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE5E7EB), width: 1.2),
                ),
              ),
              const SizedBox(width: 12),

              // Title Proyek & Subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: AppFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF111827),
                        height: 1.35,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.subtitle,
                      style: AppFonts.inter(
                        fontSize: 12.5,
                        color: const Color(0xFF4B5563),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Baris Bawah: Chip Tag Keahlian (Kiri) & 3 Tombol Aksi (Kanan)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Tag Chips
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: item.skills.map((s) => _buildTagChip(s)).toList(),
                ),
              ),

              const SizedBox(width: 8),

              // 3 Tombol Aksi Kanan (Lihat, Edit, Hapus)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildSmallActionButton(
                    icon: Icons.description_outlined,
                    color: const Color(0xFF6B7280),
                    onTap: () => _showDetailSheet(
                      title: item.title,
                      subtitle: item.subtitle,
                      tags: item.skills,
                    ),
                  ),
                  const SizedBox(width: 6),
                  _buildSmallActionButton(
                    icon: Icons.edit_outlined,
                    color: const Color(0xFF6B7280),
                    onTap: () => _showAddOrEditProjectDialog(item: item),
                  ),
                  const SizedBox(width: 6),
                  _buildSmallActionButton(
                    icon: Icons.delete_outline_rounded,
                    color: const Color(0xFFEF4444),
                    onTap: () => _confirmDeleteProject(item),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Chip Tag Biru Navy Solid
  Widget _buildTagChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2090),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: AppFonts.inter(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  /// Tombol Persegi Kecil (Outline)
  Widget _buildSmallActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 14, color: color),
      ),
    );
  }
}

