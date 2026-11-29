import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/app_fonts.dart';
import '../../../models/lowongan_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/job_feed_provider.dart';
import '../../../services/auth_service.dart';
import '../dashboard/widgets/lowongan_card.dart';
import '../dashboard/widgets/search_bar_widget.dart';
import 'detail_lowongan_page.dart';

/// Halaman Lowongan (Daftar Lowongan) aplikasi TALENTA
/// Identik dengan screenshot referensi (Frame acuan 880px / 2 = 440dp):
/// - Status bar & SafeArea asli sistem, latar putih polos (#FFFFFF), ikon gelap.
/// - Header: Tombol kembali chevron "<" hitam (x25dp), Judul "Lowongan" (x73dp, Inter semibold 20dp, #111),
///   Subjudul "Jelajahi peluang karier yang tersedia." (x73dp, Inter regular 10.5dp, #222).
/// - Search bar: x24.5dp..406.5dp (tinggi 44dp), putih, border #C9CDD8, radius 10dp,
///   placeholder "Cari posisi atau perusahaan...".
/// - Chip kategori: scroll horizontal tanpa scrollbar (tinggi 30dp, gap 8dp, pill):
///   "Semua Pekerjaan" (#0A2090 aktif), "Frontend Dev", "UIUX Designer", "Backend Dev".
/// - Judul section: "Lowongan Terbaru" (x26dp, Inter bold 17dp, #111) & "Lihat Semua" (x402.5dp, semibold 13dp, #2563EB).
/// - Daftar kartu lowongan: WhiteJobListingCard (tinggi 154dp, jarak antar kartu 24dp),
///   infinite scroll / pagination, skeleton loading, dan empty state ("Lowongan tidak ditemukan").
class PeluangPage extends StatefulWidget {
  final VoidCallback? onBackToHome;

  const PeluangPage({
    super.key,
    this.onBackToHome,
  });

  @override
  State<PeluangPage> createState() => _PeluangPageState();
}

class _PeluangPageState extends State<PeluangPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _selectedCategory = 'Semua Pekerjaan';
  late List<LowonganModel> _allJobs;
  late List<LowonganModel> _filteredJobs;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  int _visibleCount = 5;

  final List<String> _categories = const [
    'Semua Pekerjaan',
    'Frontend Dev',
    'UIUX Designer',
    'Backend Dev',
  ];

  @override
  void initState() {
    super.initState();
    _allJobs = LowonganModel.getPeluangList();
    _filteredJobs = List<LowonganModel>.from(_allJobs);
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadJobsFromApi());
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _isLoadingMore) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 100) {
      final feed = context.read<JobFeedProvider?>();
      final totalLen = (feed != null && feed.hasRemoteData && feed.jobs.isNotEmpty)
          ? _filterJobs(feed.jobs).length
          : _filteredJobs.length;
      if (_visibleCount < totalLen) {
        setState(() => _isLoadingMore = true);
        Future<void>.delayed(const Duration(milliseconds: 250), () {
          if (!mounted) return;
          setState(() {
            _visibleCount = (_visibleCount + 5).clamp(0, totalLen);
            _isLoadingMore = false;
          });
        });
      }
    }
  }

  Future<void> _loadJobsFromApi({String? search, bool showSkeleton = false}) async {
    if (!mounted) return;
    final auth = context.read<AuthProvider?>();
    final service = auth?.service ?? AuthService();

    if (showSkeleton) {
      setState(() => _isLoading = true);
    }

    final effectiveSearch = (search ?? _searchController.text).trim();
    final categoryParam =
        _selectedCategory == 'Semua Pekerjaan' ? '' : _selectedCategory;

    if (effectiveSearch.isEmpty && categoryParam.isEmpty) {
      await context.read<JobFeedProvider?>()?.refresh();
    }

    final remoteJobs = await service.fetchJobs(
      token: auth?.token,
      category: categoryParam,
      search: effectiveSearch,
    );

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (remoteJobs.isNotEmpty) {
        _allJobs = remoteJobs;
      }
    });
    _applyLocalFilter(search: search);
  }

  List<LowonganModel> _filterJobs(List<LowonganModel> source, {String? search}) {
    final q = (search ?? _searchController.text).trim().toLowerCase();
    final cat = _selectedCategory;

    return source.where((job) {
      bool matchCat = true;
      if (cat != 'Semua Pekerjaan') {
        final lowerCat = cat.toLowerCase();
        final inTitle = job.judul.toLowerCase().contains(lowerCat) ||
            (job.kategori ?? '').toLowerCase().contains(lowerCat) ||
            (lowerCat.contains('frontend') &&
                job.judul.toLowerCase().contains('front-end')) ||
            (lowerCat.contains('uiux') &&
                (job.judul.toLowerCase().contains('ui') ||
                    job.tags.any((t) => t.toLowerCase().contains('figma')))) ||
            (lowerCat.contains('backend') &&
                (job.judul.toLowerCase().contains('back') ||
                    job.tags.any((t) => t.toLowerCase().contains('laravel'))));
        matchCat = inTitle;
      }

      bool matchSearch = true;
      if (q.isNotEmpty) {
        final inJudul = job.judul.toLowerCase().contains(q);
        final inCompany = job.namaPerusahaan.toLowerCase().contains(q);
        final inTags = job.tags.any((t) => t.toLowerCase().contains(q));
        final inLokasi = job.lokasi.toLowerCase().contains(q);
        matchSearch = inJudul || inCompany || inTags || inLokasi;
      }

      return matchCat && matchSearch;
    }).toList();
  }

  void _applyLocalFilter({String? search}) {
    final feed = context.read<JobFeedProvider?>();
    final source =
        (feed != null && feed.hasRemoteData && feed.jobs.isNotEmpty)
            ? feed.jobs
            : _allJobs;
    final result = _filterJobs(source, search: search);

    if (!mounted) return;
    setState(() {
      _filteredJobs = result;
      _visibleCount = result.length > 5 ? 5 : result.length;
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _toggleBookmark(LowonganModel current) {
    final feed = context.read<JobFeedProvider?>();
    if (feed != null && feed.hasRemoteData && feed.jobs.any((j) => j.id == current.id)) {
      feed.toggleBookmark(current);
      return;
    }

    final updated = current.copyWith(isBookmarked: !current.isBookmarked);
    setState(() {
      final filteredIdx = _filteredJobs.indexWhere((j) => j.id == current.id);
      if (filteredIdx != -1) _filteredJobs[filteredIdx] = updated;
      final masterIndex = _allJobs.indexWhere((j) => j.id == current.id);
      if (masterIndex != -1) _allJobs[masterIndex] = updated;
    });

    final auth = context.read<AuthProvider?>();
    final token = auth?.token;
    if (token != null && token.isNotEmpty) {
      auth!.service.toggleJobBookmark(token: token, jobId: current.id);
    }
  }

  void _openDetail(LowonganModel item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailLowonganPage(lowongan: item),
      ),
    );
  }

  void _handleBack() {
    if (widget.onBackToHome != null) {
      widget.onBackToHome!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final feed = context.watch<JobFeedProvider?>();
    final activeFiltered =
        (feed != null && feed.hasRemoteData && feed.jobs.isNotEmpty)
            ? _filterJobs(feed.jobs)
            : _filteredJobs;
    final limit = _visibleCount < 5 ? 5 : _visibleCount;
    final displayedJobs = activeFiltered.take(limit).toList();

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
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: const Color(0xFF0A2090),
            onRefresh: () => _loadJobsFromApi(),
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Offset dari bawah status bar: y186 - 120 = ~19dp
                const SizedBox(height: 19),

                // 1. Header: Chevron "<" hitam di x25dp (50px) + Judul "Lowongan" & Subjudul di x73dp (146px)
                Padding(
                  padding: const EdgeInsets.only(left: 22, right: 24),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Tombol kembali chevron "<" hitam
                      GestureDetector(
                        onTap: _handleBack,
                        behavior: HitTestBehavior.opaque,
                        child: const SizedBox(
                          width: 30,
                          height: 36,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Icon(
                              Icons.chevron_left_rounded,
                              size: 32,
                              color: Color(0xFF111111),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 21),
                      // Judul "Lowongan" (Inter semibold 20dp / 40px, #111) & Subjudul (regular 10.5dp / 21px, #222)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Lowongan',
                              style: AppFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF111111),
                                height: 1.15,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Jelajahi peluang karier yang tersedia.',
                              style: AppFonts.inter(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF222222),
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // 2. Search Bar (x49-813 -> left 24.5dp, right 33.5dp, tinggi 44dp / 88px)
                Padding(
                  padding: const EdgeInsets.only(left: 24.5, right: 33.5),
                  child: SearchBarWidget(
                    controller: _searchController,
                    hintText: 'Cari posisi atau perusahaan...',
                    showFilterButton: false,
                    onChanged: (query) {
                      _applyLocalFilter(search: query);
                      _loadJobsFromApi(search: query);
                    },
                  ),
                ),

                const SizedBox(height: 17.5),

                // 3. Chip Kategori (scroll horizontal tanpa scrollbar, tinggi 30dp / 60px, gap 8dp / 16px, pill)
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
                            _applyLocalFilter();
                            _loadJobsFromApi();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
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

                const SizedBox(height: 24),

                // 4. Judul Section (tengah y≈535): "Lowongan Terbaru" (x52 / 26dp, bold 17dp / 34px, #111)
                //    & "Lihat Semua" (rata kanan di x805 / right 37.5dp, semibold 13dp / 26px, #2563EB)
                Padding(
                  padding: const EdgeInsets.only(left: 26, right: 37.5),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          'Lowongan Terbaru',
                          style: AppFonts.inter(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF111111),
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          _searchController.clear();
                          setState(() => _selectedCategory = 'Semua Pekerjaan');
                          _applyLocalFilter(search: '');
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 2,
                          ),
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
                  ),
                ),

                const SizedBox(height: 22),

                // 5. Daftar Kartu Lowongan (x48-832 -> margin horizontal 24dp)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _buildJobListContent(displayedJobs),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildJobListContent(List<LowonganModel> displayedJobs) {
    if (_isLoading) {
      return Column(
        children: List.generate(3, (_) => _buildSkeletonCard()),
      );
    }

    if (displayedJobs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.work_off_outlined,
                size: 42,
                color: Color(0xFF9CA3AF),
              ),
              const SizedBox(height: 12),
              Text(
                'Lowongan tidak ditemukan',
                style: AppFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF4B5563),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        ListView.builder(
          itemCount: displayedJobs.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemBuilder: (context, index) {
            final item = displayedJobs[index];
            return WhiteJobListingCard(
              lowongan: item,
              onTap: () => _openDetail(item),
              onBookmarkTap: () => _toggleBookmark(item),
            );
          },
        ),
        if (_isLoadingMore) _buildSkeletonCard(),
      ],
    );
  }

  Widget _buildSkeletonCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      height: 154,
      padding: const EdgeInsets.fromLTRB(16, 11, 15, 13.5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: const BoxDecoration(
                  color: Color(0xFFE5E7EB),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10.5),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 13,
                      width: 180,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 10,
                      width: 110,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 10,
            width: 140,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(
              3,
              (_) => Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Container(
                  width: 60,
                  height: 21,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
          ),
          const Spacer(),
          const Divider(height: 1, thickness: 1, color: Color(0xFFE5E7EB)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 11,
                width: 120,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Container(
                width: 80,
                height: 27,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
