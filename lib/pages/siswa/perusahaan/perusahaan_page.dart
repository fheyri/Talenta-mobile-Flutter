import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_fonts.dart';
import '../../../models/company_model.dart';
import '../../../services/auth_service.dart';
import 'detail_perusahaan_page.dart';

/// Halaman Perusahaan (Daftar Perusahaan Mitra TALENTA)
/// Ukuran layar iPhone 390x844 portrait, font Inter, 100% Bahasa Indonesia.
class PerusahaanPage extends StatefulWidget {
  final VoidCallback? onBackToHome;
  final ValueChanged<CompanyModel>? onCompanyTap;

  const PerusahaanPage({
    super.key,
    this.onBackToHome,
    this.onCompanyTap,
  });

  @override
  State<PerusahaanPage> createState() => _PerusahaanPageState();
}

class _PerusahaanPageState extends State<PerusahaanPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  String _selectedIndustry = 'Semua Industri';
  late List<CompanyModel> _allCompanies;
  late List<CompanyModel> _filteredCompanies;

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasError = false;
  int _visibleCount = 7;

  List<String> _industries = const [
    'Semua Industri',
    'Teknologi IT',
    'Mesin',
    'Media Komunikasi',
  ];

  @override
  void initState() {
    super.initState();
    _allCompanies = CompanyModel.getDummyList();
    _filteredCompanies = List<CompanyModel>.from(_allCompanies);
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadCompaniesFromApi());
  }

  Future<void> _loadCompaniesFromApi({String? search}) async {
    final service = AuthService();
    final remote = await service.fetchCompanies(query: search ?? _searchController.text);
    if (!mounted || remote.isEmpty) return;
    final dynamicIndustries = <String>{'Semua Industri'};
    for (final c in remote) {
      if (c.industry.trim().isNotEmpty) {
        dynamicIndustries.add(c.industry.trim());
      }
    }
    setState(() {
      _allCompanies = remote;
      _industries = dynamicIndustries.toList();
      if (!_industries.contains(_selectedIndustry)) {
        _selectedIndustry = 'Semua Industri';
      }
      _applyFilter(search: search);
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _isLoadingMore) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 80) {
      if (_visibleCount < _filteredCompanies.length) {
        setState(() => _isLoadingMore = true);
        Future<void>.delayed(const Duration(milliseconds: 300), () {
          if (!mounted) return;
          setState(() {
            _visibleCount = (_visibleCount + 4).clamp(0, _filteredCompanies.length);
            _isLoadingMore = false;
          });
        });
      }
    }
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _applyFilter(search: query);
    });
  }

  void _applyFilter({String? search}) {
    final q = (search ?? _searchController.text).trim().toLowerCase();
    final ind = _selectedIndustry;

    final result = _allCompanies.where((comp) {
      bool matchIndustry = true;
      if (ind != 'Semua Industri') {
        final lowerInd = ind.toLowerCase();
        final compInd = comp.industry.toLowerCase();
        if (lowerInd == 'media komunikasi') {
          matchIndustry = compInd.contains('media') || compInd.contains('komunikasi');
        } else if (lowerInd == 'teknologi it') {
          matchIndustry = compInd.contains('teknologi') || compInd.contains('it');
        } else {
          matchIndustry = compInd.contains(lowerInd);
        }
      }

      bool matchSearch = true;
      if (q.isNotEmpty) {
        final inName = comp.name.toLowerCase().contains(q);
        final inIndustry = comp.industry.toLowerCase().contains(q);
        final inCity = comp.city.toLowerCase().contains(q);
        final inProvince = comp.province.toLowerCase().contains(q);
        matchSearch = inName || inIndustry || inCity || inProvince;
      }

      return matchIndustry && matchSearch;
    }).toList();

    setState(() {
      _filteredCompanies = result;
      _visibleCount = result.length > 7 ? 7 : result.length;
      _hasError = false;
    });
  }

  void _retryLoading() {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    Future<void>.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _applyFilter();
      });
    });
  }

  void _handleBack() {
    if (widget.onBackToHome != null) {
      widget.onBackToHome!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _handleCompanyClick(CompanyModel company) {
    if (widget.onCompanyTap != null) {
      widget.onCompanyTap!(company);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailPerusahaanPage(
          company: company,
          onBack: () => Navigator.pop(context),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayedList = _filteredCompanies.take(_visibleCount).toList();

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header (Tombol kembali, Judul 24px semibold, Subjudul 13px)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 20, 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: _handleBack,
                      behavior: HitTestBehavior.opaque,
                      child: const SizedBox(
                        width: 32,
                        height: 38,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Icon(
                            Icons.chevron_left_rounded,
                            size: 34,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Perusahaan',
                            style: AppFonts.inter(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF111827),
                              letterSpacing: -0.4,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Jelajahi perusahaan dan peluang karier.',
                            style: AppFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF4B5563),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Search Bar (Full width, tinggi ±48px, border 1.5px, radius 12px)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFD1D5DB),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 14),
                      const Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: Color(0xFF9CA3AF),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                          style: AppFonts.inter(
                            fontSize: 13.5,
                            color: const Color(0xFF111827),
                          ),
                          decoration: InputDecoration(
                            hintText: 'Cari posisi atau perusahaan...',
                            hintStyle: AppFonts.inter(
                              fontSize: 13,
                              color: const Color(0xFF9CA3AF),
                              fontWeight: FontWeight.w400,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      if (_searchController.text.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            _applyFilter(search: '');
                          },
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Icon(Icons.close_rounded, size: 18, color: Color(0xFF9CA3AF)),
                          ),
                        ),
                      const SizedBox(width: 6),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 3. Filter Industri (Scrollable pill chips tanpa scrollbar)
              SizedBox(
                height: 40,
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _industries.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final item = _industries[index];
                      final isSelected = item == _selectedIndustry;

                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedIndustry = item);
                          _applyFilter();
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF0B1F9E) : Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            border: isSelected
                                ? null
                                : Border.all(
                                    color: const Color(0xFFD1D5DB),
                                    width: 1.2,
                                  ),
                          ),
                          child: Text(
                            item,
                            style: AppFonts.inter(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                              color: isSelected ? Colors.white : const Color(0xFF111827),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 4. Daftar Kartu Perusahaan (Vertical List)
              Expanded(
                child: _buildListBody(displayedList),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListBody(List<CompanyModel> displayedList) {
    if (_isLoading) {
      return _buildSkeletonList();
    }

    if (_hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, size: 48, color: Color(0xFFDC2626)),
              const SizedBox(height: 12),
              Text(
                'Gagal memuat data perusahaan.',
                style: AppFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _retryLoading,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0B1F9E),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (displayedList.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFFF3F4F6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.business_outlined,
                  size: 32,
                  color: Color(0xFF9CA3AF),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Perusahaan tidak ditemukan',
                style: AppFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Coba gunakan kata kunci atau filter industri lain.',
                textAlign: TextAlign.center,
                style: AppFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      itemCount: displayedList.length + (_isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == displayedList.length) {
          return _buildSkeletonCard();
        }
        final item = displayedList[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _CompanyCard(
            company: item,
            onTap: () => _handleCompanyClick(item),
          ),
        );
      },
    );
  }

  Widget _buildSkeletonList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      itemCount: 5,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: _buildSkeletonCard(),
      ),
    );
  }

  Widget _buildSkeletonCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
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
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 16, width: 160, color: const Color(0xFFE5E7EB)),
                    const SizedBox(height: 8),
                    Container(height: 12, width: 100, color: const Color(0xFFF3F4F6)),
                  ],
                ),
              ),
              Container(
                width: 80,
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E7FF),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(height: 12, width: 140, color: const Color(0xFFF3F4F6)),
        ],
      ),
    );
  }
}

/// Kartu Perusahaan Sesuai Mockup Referensi
class _CompanyCard extends StatelessWidget {
  final CompanyModel company;
  final VoidCallback onTap;

  const _CompanyCard({
    required this.company,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final jobsText = company.openJobsCount > 0
        ? '${company.openJobsCount} Lowongan'
        : 'Belum ada lowongan';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Baris Atas: Logo Kotak + Nama & Industri + Badge Lowongan & Chevron
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Kotak Logo (±56px) rounded border tipis
                    _buildLogoBox(),

                    const SizedBox(width: 14),

                    // Nama Perusahaan + Industri
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  company.name,
                                  style: AppFonts.inter(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF111827),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (company.isVerified) ...[
                                const SizedBox(width: 5),
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 16,
                                  color: Color(0xFF2563EB),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            company.industry,
                            style: AppFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF6B7280),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Badge Pill Biru Muda (#E0E7FF) + Chevron
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0E7FF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          jobsText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.inter(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2563EB),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 6),

                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: Color(0xFF111827),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Baris Bawah: Ikon Lokasi + "Kota, Provinsi"
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: Color(0xFF4B5563),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        company.locationFormatted,
                        style: AppFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF4B5563),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoBox() {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: _buildLogoContent(),
      ),
    );
  }

  Widget _buildLogoContent() {
    if (company.logoUrl != null && company.logoUrl!.isNotEmpty) {
      if (company.logoUrl!.startsWith('http')) {
        return Image.network(
          company.logoUrl!,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _buildFallbackInitial(),
        );
      }
      return Image.asset(
        company.logoUrl!,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _buildFallbackInitial(),
      );
    }

    final tag = company.logoTag?.toLowerCase();
    if (tag == 'solu') {
      return Padding(
        padding: const EdgeInsets.all(6),
        child: Image.asset(
          'assets/images/solu_logo.png',
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _buildFallbackInitial(),
        ),
      );
    }
    if (tag == 'bca') {
      return Padding(
        padding: const EdgeInsets.all(4),
        child: Image.asset(
          'assets/images/bca_logo_circle.png',
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _buildFallbackInitial(),
        ),
      );
    }

    // Default icon logo khas UEN / merah putih sesuai mockup
    return Center(
      child: Container(
        width: 32,
        height: 22,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0xFFEF4444), width: 2),
        ),
        child: Center(
          child: Text(
            company.name.isNotEmpty ? company.name[0].toUpperCase() : 'C',
            style: AppFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: const Color(0xFFEF4444),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackInitial() {
    final initial = company.name.isNotEmpty ? company.name[0].toUpperCase() : 'P';
    return Center(
      child: Text(
        initial,
        style: AppFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF0B1F9E),
        ),
      ),
    );
  }
}

