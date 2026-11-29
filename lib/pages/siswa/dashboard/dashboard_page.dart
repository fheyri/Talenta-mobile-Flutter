import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/app_fonts.dart';
import '../../../models/lowongan_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/job_feed_provider.dart';
import '../../../services/auth_service.dart';
import '../../../services/token_storage.dart';
import '../../../screens/siswa/notifikasi/notifikasi_screen.dart';
import '../peluang/detail_lowongan_page.dart';
import 'location_picker_page.dart';
import 'widgets/header_section.dart';
import 'widgets/lowongan_card.dart';
import 'widgets/search_bar_widget.dart';

class DashboardPage extends StatefulWidget {
  final ValueChanged<int>? onNavigateToTab;
  final bool isActive;

  const DashboardPage({
    super.key,
    this.onNavigateToTab,
    this.isActive = true,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late List<LowonganModel> _featuredItems;
  late List<LowonganModel> _lowonganList;
  final TextEditingController _searchController = TextEditingController();
  final TokenStorage _storage = TokenStorage();
  String _selectedCategory = 'Semua Pekerjaan';
  String? _selectedLocation;
  int _lastArrivalTick = 0;

  final List<String> _categories = const [
    'Semua Pekerjaan',
    'Frontend Dev',
    'UIUX Designer',
    'Backend Dev',
  ];

  @override
  void initState() {
    super.initState();
    _featuredItems = LowonganModel.getFeaturedDummyList();
    _lowonganList = LowonganModel.getDummyList();
    _loadSavedLocation();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadJobsFromApi();
      final feed = context.read<JobFeedProvider?>();
      if (feed != null) {
        _lastArrivalTick = feed.arrivalTick;
      }
    });
  }

  Future<void> _loadSavedLocation() async {
    final saved = await _storage.readSelectedLocation();
    if (mounted && saved != null && saved.isNotEmpty) {
      setState(() => _selectedLocation = saved);
    }
  }

  Future<void> _loadJobsFromApi({String? search}) async {
    if (!mounted) return;
    final auth = context.read<AuthProvider?>();
    final service = auth?.service ?? AuthService();
    final effectiveSearch = (search ?? _searchController.text).trim();
    final categoryParam =
        _selectedCategory == 'Semua Pekerjaan' ? '' : _selectedCategory;

    // Jika filter kosong, sinkronkan lewat JobFeedProvider utama
    if (effectiveSearch.isEmpty && categoryParam.isEmpty) {
      await context.read<JobFeedProvider?>()?.refresh();
    }

    final remoteJobs = await service.fetchJobs(
      token: auth?.token,
      search: effectiveSearch,
      category: categoryParam,
    );
    if (!mounted || remoteJobs.isEmpty) return;
    setState(() {
      if (remoteJobs.length >= 3) {
        _featuredItems = remoteJobs.take(5).toList();
      } else {
        final fallback = LowonganModel.getFeaturedDummyList();
        _featuredItems = <LowonganModel>[
          ...remoteJobs,
          ...fallback.take(5 - remoteJobs.length),
        ];
      }
      _lowonganList = remoteJobs;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleBookmark(LowonganModel current, int index) {
    final feed = context.read<JobFeedProvider?>();
    if (feed != null && feed.hasRemoteData && feed.jobs.any((j) => j.id == current.id)) {
      feed.toggleBookmark(current);
      return;
    }

    setState(() {
      _lowonganList[index] = current.copyWith(isBookmarked: !current.isBookmarked);
    });
    final auth = context.read<AuthProvider?>();
    final token = auth?.token;
    if (token != null && token.isNotEmpty) {
      auth!.service.toggleJobBookmark(token: token, jobId: current.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider?>();
    final feed = context.watch<JobFeedProvider?>();
    final user = auth?.user;
    final userName = (user?.name != null && user!.name.trim().isNotEmpty)
        ? user.name.trim()
        : 'El';
    final userLocation = _selectedLocation ??
        ((user?.alamat != null && user!.alamat!.trim().isNotEmpty)
            ? user.alamat!.trim()
            : 'Bogor, Jawa Barat');

    final isDefaultFilter =
        _searchController.text.trim().isEmpty && _selectedCategory == 'Semua Pekerjaan';

    List<LowonganModel> activeFeatured = _featuredItems;
    List<LowonganModel> activeList = _lowonganList;

    if (isDefaultFilter && feed != null && feed.hasRemoteData && feed.jobs.isNotEmpty) {
      activeList = feed.jobs;
      if (feed.jobs.length >= 3) {
        activeFeatured = feed.jobs.take(5).toList();
      } else {
        final fallback = LowonganModel.getFeaturedDummyList();
        activeFeatured = <LowonganModel>[
          ...feed.jobs,
          ...fallback.take(5 - feed.jobs.length),
        ];
      }
    }

    if (feed != null && feed.arrivalTick > _lastArrivalTick && feed.latestArrival != null) {
      final arrived = feed.latestArrival!;
      _lastArrivalTick = feed.arrivalTick;
      if (widget.isActive) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  'Lowongan baru: ${arrived.judul} (${arrived.namaPerusahaan})',
                  style: AppFonts.inter(fontSize: 13, color: Colors.white),
                ),
                backgroundColor: const Color(0xFF0A2090),
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 4),
                action: SnackBarAction(
                  label: 'Lihat',
                  textColor: const Color(0xFFFBBF24),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DetailLowonganPage(lowongan: arrived),
                      ),
                    );
                  },
                ),
              ),
            );
        });
      }
    }

    final topPadding = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: RefreshIndicator(
          color: const Color(0xFF0A2090),
          onRefresh: () => _loadJobsFromApi(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            child: Stack(
            children: [
              // 1. Latar Gradasi Vertikal #7FA0F0 (atas) ke putih (edge-to-edge sampai belakang status bar sistem)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 145 + topPadding,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF7FA0F0),
                        Color(0xFFC2D4F9),
                        Colors.white,
                      ],
                      stops: [0.0, 0.58, 1.0],
                    ),
                  ),
                ),
              ),

              // 2. Konten Halaman Beranda (Padding atas sebesar tinggi status bar asli / SafeArea)
              SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 18),

                    // Header (Avatar bulat 50×50dp, My Location + Bogor, Jawa Barat, Lonceng 46×46dp)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: HeaderSection(
                        namaSiswa: userName,
                        lokasi: userLocation,
                        unreadCount: feed?.unreadNotificationCount ?? 0,
                        onNotificationTap: () {
                          feed?.markNotificationsRead();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const NotifikasiScreen(),
                            ),
                          );
                        },
                        onLocationTap: () async {
                          final selected = await Navigator.of(context).push<String>(
                            MaterialPageRoute(
                              builder: (_) => LocationPickerPage(
                                currentLocation: userLocation,
                              ),
                            ),
                          );
                          if (selected != null && mounted) {
                            await _storage.writeSelectedLocation(selected);
                            if (mounted) {
                              setState(() => _selectedLocation = selected);
                            }
                          }
                        },
                        onProfileTap: () {
                          if (widget.onNavigateToTab != null) {
                            widget.onNavigateToTab!(4);
                          }
                        },
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Search Bar (x49-813 / margin kiri 24.5dp, kanan 33.5dp, tinggi 44dp / 88px)
                    Padding(
                      padding: const EdgeInsets.only(left: 24.5, right: 33.5),
                      child: SearchBarWidget(
                        controller: _searchController,
                        hintText: 'Cari posisi atau perusahaan...',
                        showFilterButton: false,
                        onChanged: (query) {
                          _loadJobsFromApi(search: query);
                        },
                      ),
                    ),

                    const SizedBox(height: 17.5),

                    // Baris Chip Kategori (Horizontal scroll tanpa scrollbar, tinggi 30dp / 60px, gap 8dp / 16px, pill)
                    SizedBox(
                      height: 30,
                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context)
                            .copyWith(scrollbars: false),
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: _categories.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final cat = _categories[index];
                            final isSelected = cat == _selectedCategory;
                            return GestureDetector(
                              onTap: () {
                                setState(() => _selectedCategory = cat);
                                _loadJobsFromApi();
                              },
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF0A2090)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(30),
                                  border: isSelected
                                      ? null
                                      : Border.all(
                                          color: const Color(0xFFD3D6DE),
                                          width: 1.0,
                                        ),
                                ),
                                child: Text(
                                  cat,
                                  style: AppFonts.inter(
                                    fontSize: 11,
                                    fontWeight: isSelected
                                        ? FontWeight.w500
                                        : FontWeight.w400,
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF1A1A2E),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Judul Section: "Lowongan Terbaru" (Inter bold 17dp / 34px, #111) & "Lihat Semua" (semibold 13dp / 26px, #2563EB)
                    Padding(
                      padding: const EdgeInsets.only(left: 24, right: 37.5),
                      child: _buildSectionHeader(
                        title: 'Lowongan Terbaru',
                        onLihatSemuaTap: () {
                          if (widget.onNavigateToTab != null) {
                            widget.onNavigateToTab!(1);
                          }
                        },
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Kartu Featured Bertumpuk (Auto-Rotate 3-5 Lowongan + Swipe + Pause on Touch)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: StackedFeaturedJobCard(
                        items: activeFeatured,
                        isActive: widget.isActive,
                        onViewJobTap: (activeJob) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  DetailLowonganPage(lowongan: activeJob),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 26),

                    // Daftar Kartu Lowongan Putih (x48-832 -> margin horizontal 24dp)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: ListView.builder(
                        itemCount: activeList.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        itemBuilder: (context, index) {
                          final item = activeList[index];
                          return WhiteJobListingCard(
                            lowongan: item,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      DetailLowonganPage(lowongan: item),
                                ),
                              );
                            },
                            onBookmarkTap: () => _toggleBookmark(item, index),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required VoidCallback onLihatSemuaTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text(
            title,
            style: AppFonts.inter(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF111111),
              letterSpacing: -0.2,
            ),
          ),
        ),
        InkWell(
          onTap: onLihatSemuaTap,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
            child: Text(
              'Lihat Semua',
              style: AppFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2563EB),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
