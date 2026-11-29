import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/app_fonts.dart';
import '../../../core/app_theme.dart';
import '../../../models/lowongan_model.dart';
import '../../../pages/siswa/peluang/detail_lowongan_page.dart';
import '../../../pages/siswa/tes_psikologi/tes_psikologi_page.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/job_feed_provider.dart';
import '../../../services/auth_service.dart';
import '../../../services/token_storage.dart';

class NotifikasiItem {
  final String id;
  final String title;
  final String message;
  final String time;
  final String type; // 'lowongan', 'psikotes', 'sistem'
  final LowonganModel? job;
  bool isRead;

  NotifikasiItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    this.job,
    this.isRead = false,
  });
}

class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  String _selectedTab = 'Semua';
  bool _loading = true;
  final Set<String> _readIds = <String>{};
  final TokenStorage _storage = TokenStorage();

  List<NotifikasiItem> _items = <NotifikasiItem>[];

  static final List<NotifikasiItem> _fallbackStatic = [
    NotifikasiItem(
      id: 'sys_psikotes_1',
      title: 'Pengingat Batas Tes Psikotes',
      message: 'Tes Penalaran Logika & Bakat Minat tersedia untuk dikerjakan.',
      time: 'Info Tes',
      type: 'psikotes',
      isRead: true,
    ),
    NotifikasiItem(
      id: 'sys_info_1',
      title: 'Selamat Datang di TALENTA',
      message: 'Pantau terus lowongan kerja terbaru dari perusahaan mitra BKK.',
      time: 'Sistem',
      type: 'sistem',
      isRead: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.read<JobFeedProvider?>()?.markNotificationsRead();
      final savedIds = await _storage.readNotificationIds();
      if (mounted) {
        _readIds.addAll(savedIds);
      }
      _loadNotifications();
    });
  }

  Future<void> _loadNotifications() async {
    final auth = context.read<AuthProvider?>();
    final token = auth?.token;
    final service = auth?.service ?? AuthService();
    final remote = await service.fetchNotifications(token: token);

    if (!mounted) return;
    final List<NotifikasiItem> next = <NotifikasiItem>[];

    if (remote != null && remote.isNotEmpty) {
      for (final raw in remote) {
        final id = (raw['id'] ?? '').toString();
        final nid = 'notif_$id';
        final jobMap = raw['job'];
        final job = jobMap is Map
            ? LowonganModel.fromJson(Map<String, dynamic>.from(jobMap))
            : null;
        final serverRead = raw['is_read'] == true;
        next.add(
          NotifikasiItem(
            id: nid,
            title: (raw['title'] ?? 'Lowongan Baru').toString(),
            message: (raw['message'] ?? '').toString(),
            time: (raw['time'] ?? 'Baru saja').toString(),
            type: (raw['type'] ?? 'lowongan').toString(),
            job: job,
            isRead: serverRead || _readIds.contains(nid) || _readIds.contains('job_$id'),
          ),
        );
      }
    } else {
      final feed = context.read<JobFeedProvider?>();
      if (feed != null && feed.jobs.isNotEmpty) {
        for (final job in feed.jobs.take(15)) {
          final nid = 'job_${job.id}';
          next.add(
            NotifikasiItem(
              id: nid,
              title: 'Lowongan Baru: ${job.judul}',
              message: (job.pesanNotifikasi != null &&
                      job.pesanNotifikasi!.trim().isNotEmpty)
                  ? job.pesanNotifikasi!.trim()
                  : '${job.namaPerusahaan} membuka posisi ${job.judul}.',
              time: job.waktuPosting.isNotEmpty ? job.waktuPosting : 'Baru saja',
              type: 'lowongan',
              job: job,
              isRead: _readIds.contains(nid),
            ),
          );
        }
      }
    }

    next.addAll(_fallbackStatic);

    setState(() {
      _items = next;
      _loading = false;
    });
  }

  List<NotifikasiItem> get _filteredItems {
    if (_selectedTab == 'Lowongan') {
      return _items.where((e) => e.type == 'lowongan').toList();
    }
    if (_selectedTab == 'Psikotes') {
      return _items.where((e) => e.type == 'psikotes').toList();
    }
    return _items;
  }

  void _markAllAsRead() {
    setState(() {
      for (final item in _items) {
        item.isRead = true;
        _readIds.add(item.id);
      }
    });
    _storage.writeNotificationIds(_readIds);
    context.read<JobFeedProvider?>()?.markNotificationsRead();
    final auth = context.read<AuthProvider?>();
    if (auth?.token != null && auth!.token!.isNotEmpty) {
      auth.service.markNotificationsRead(token: auth.token);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Semua notifikasi ditandai sebagai dibaca'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _items.where((e) => !e.isRead).length;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
        centerTitle: false,
        title: Text(
          'Notifikasi',
          style: AppFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E293B),
          ),
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: _markAllAsRead,
              child: Text(
                'Tandai Dibaca',
                style: AppFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Filter Tabs
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
              ),
            ),
            child: Row(
              children: ['Semua', 'Lowongan', 'Psikotes'].map((tab) {
                final isSelected = _selectedTab == tab;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: isSelected,
                    label: Text(tab),
                    labelStyle: AppFonts.inter(
                      fontSize: 12.5,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected ? Colors.white : const Color(0xFF475569),
                    ),
                    backgroundColor: const Color(0xFFF8FAFC),
                    selectedColor: AppColors.primary,
                    showCheckmark: false,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? Colors.transparent : const Color(0xFFE2E8F0),
                      ),
                    ),
                    onSelected: (_) => setState(() => _selectedTab = tab),
                  ),
                );
              }).toList(),
            ),
          ),

          // Daftar Notifikasi
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadNotifications,
                    child: _filteredItems.isEmpty
                        ? ListView(
                            children: [
                              const SizedBox(height: 120),
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.notifications_none_rounded,
                                      size: 56,
                                      color: Colors.grey.shade300,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Belum ada notifikasi',
                                      style: AppFonts.inter(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: _filteredItems.length,
                            separatorBuilder: (_, __) => const Divider(
                              height: 1,
                              thickness: 1,
                              color: Color(0xFFF1F5F9),
                            ),
                            itemBuilder: (context, index) {
                              final item = _filteredItems[index];

                              final IconData iconData;
                              final Color iconColor;
                              final Color iconBg;

                              switch (item.type) {
                                case 'lowongan':
                                  iconData = Icons.work_outline_rounded;
                                  iconColor = const Color(0xFF2563EB);
                                  iconBg = const Color(0xFFEFF6FF);
                                  break;
                                case 'psikotes':
                                  iconData = Icons.psychology_outlined;
                                  iconColor = const Color(0xFF7C3AED);
                                  iconBg = const Color(0xFFF5F3FF);
                                  break;
                                default:
                                  iconData = Icons.info_outline_rounded;
                                  iconColor = const Color(0xFF0D9488);
                                  iconBg = const Color(0xFFF0FDFA);
                              }

                              return InkWell(
                                onTap: () {
                                  setState(() {
                                    item.isRead = true;
                                    _readIds.add(item.id);
                                  });
                                  _storage.writeNotificationIds(_readIds);
                                  if (item.type == 'lowongan') {
                                    final targetJob = item.job ??
                                        LowonganModel.getFeaturedDummyList().first;
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => DetailLowonganPage(
                                          lowongan: targetJob,
                                        ),
                                      ),
                                    );
                                  } else if (item.type == 'psikotes') {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const TesPsikologiPage(),
                                      ),
                                    );
                                  }
                                },
                                child: Container(
                                  color: item.isRead
                                      ? Colors.white
                                      : const Color(0xFFF8FAFC),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 14,
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: iconBg,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          iconData,
                                          color: iconColor,
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    item.title,
                                                    style: AppFonts.inter(
                                                      fontSize: 14,
                                                      fontWeight: item.isRead
                                                          ? FontWeight.w600
                                                          : FontWeight.w700,
                                                      color: const Color(
                                                        0xFF0F172A,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                if (!item.isRead)
                                                  Container(
                                                    width: 8,
                                                    height: 8,
                                                    margin: const EdgeInsets.only(
                                                      left: 6,
                                                    ),
                                                    decoration:
                                                        const BoxDecoration(
                                                      color: Color(0xFF2563EB),
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              item.message,
                                              style: AppFonts.inter(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w400,
                                                color: const Color(0xFF475569),
                                                height: 1.4,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              item.time,
                                              style: AppFonts.inter(
                                                fontSize: 11,
                                                color: const Color(0xFF94A3B8),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}
