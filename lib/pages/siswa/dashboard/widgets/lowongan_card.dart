import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../../../core/app_fonts.dart';
import '../../../../models/lowongan_model.dart';

/// Kartu Featured Bertumpuk dengan Animasi Auto-Rotate (3-5 Lowongan dari API):
/// - 1 kartu depan (gradasi biru penuh #0A2090 -> #2F5FE8) dan 2 kartu di belakang
///   yang mengintip di atasnya (lapisan tengah #9DB5F1 dan lapisan belakang #DDE6FB).
/// - Auto-play setiap 3,5 detik dengan animasi 600ms (Curves.easeInOutCubic):
///   * Kartu depan bergerak ke belakang tumpukan: bergeser naik ±28dp, mengecil ke skala ±0.90,
///     warna memudar ke tone lapisan paling belakang (#DDE6FB), dan turun ke z-order terbawah.
///   * Kartu lapisan tengah maju ke posisi depan: turun ke posisi kartu depan, membesar ke skala 1.0,
///     dan warnanya bertransisi menjadi gradasi biru penuh.
///   * Kartu lapisan paling belakang maju satu tingkat ke lapisan tengah (#9DB5F1).
/// - Isi kartu depan tampil dengan fade-in 300ms setelah kartu mencapai posisi depan,
///   sedangkan isi kartu yang pergi ke belakang memudar lebih dulu (opacity 0 dalam 200ms).
/// - Interaksi: auto-play berhenti saat disentuh/digeser dan lanjut 5 detik setelah dilepas.
///   Swipe ke atas atau ke samping melempar kartu ke belakang secara manual.
class StackedFeaturedJobCard extends StatefulWidget {
  final List<LowonganModel> items;
  final LowonganModel? lowongan;
  final ValueChanged<LowonganModel>? onViewJobTap;
  final VoidCallback? onTap;
  final bool isActive;
  final bool enableAutoPlay;

  const StackedFeaturedJobCard({
    super.key,
    this.items = const [],
    this.lowongan,
    this.onViewJobTap,
    this.onTap,
    this.isActive = true,
    this.enableAutoPlay = true,
  });

  @override
  State<StackedFeaturedJobCard> createState() => _StackedFeaturedJobCardState();
}

class _StackedFeaturedJobCardState extends State<StackedFeaturedJobCard>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;
  Timer? _autoPlayTimer;
  Timer? _resumeDelayTimer;
  int _frontIndex = 0;
  bool _isUserInteracting = false;
  bool _isAppInForeground = true;
  Offset _dragAccumulated = Offset.zero;

  List<LowonganModel> get _effectiveItems {
    final source = widget.items.isNotEmpty
        ? widget.items
        : (widget.lowongan != null
            ? <LowonganModel>[
                widget.lowongan!,
                ...LowonganModel.getFeaturedDummyList().skip(1),
              ]
            : LowonganModel.getFeaturedDummyList());

    if (source.length >= 3) {
      return source.take(5).toList();
    }
    final fallback = LowonganModel.getFeaturedDummyList();
    final combined = <LowonganModel>[...source];
    for (final item in fallback) {
      if (combined.length >= 3) break;
      combined.add(item);
    }
    return combined;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          if (!mounted) return;
          final len = _effectiveItems.length;
          setState(() {
            _frontIndex = (_frontIndex + 1) % len;
            _controller.reset();
          });
        }
      });

    _syncTimers();
  }

  @override
  void didUpdateWidget(covariant StackedFeaturedJobCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final len = _effectiveItems.length;
    if (widget.items.isNotEmpty &&
        (oldWidget.items.isEmpty ||
            widget.items.first.id != oldWidget.items.first.id)) {
      _frontIndex = 0;
    } else if (_frontIndex >= len) {
      _frontIndex = 0;
    }
    if (oldWidget.isActive != widget.isActive ||
        oldWidget.enableAutoPlay != widget.enableAutoPlay) {
      _syncTimers();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final inFg = state == AppLifecycleState.resumed;
    if (_isAppInForeground != inFg) {
      _isAppInForeground = inFg;
      _syncTimers();
    }
  }

  bool get _canAutoPlay =>
      widget.enableAutoPlay &&
      widget.isActive &&
      _isAppInForeground &&
      !_isUserInteracting;

  void _syncTimers() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = null;
    if (!_canAutoPlay) return;

    _autoPlayTimer = Timer.periodic(
      const Duration(milliseconds: 3500),
      (_) => _rotateNext(),
    );
  }

  void _rotateNext() {
    if (!mounted || _controller.isAnimating) return;
    _controller.forward(from: 0.0);
  }

  void _onTouchStart() {
    _isUserInteracting = true;
    _dragAccumulated = Offset.zero;
    _autoPlayTimer?.cancel();
    _autoPlayTimer = null;
    _resumeDelayTimer?.cancel();
    _resumeDelayTimer = null;
  }

  void _onTouchEnd() {
    _isUserInteracting = false;
    _resumeDelayTimer?.cancel();
    if (!widget.enableAutoPlay || !widget.isActive || !_isAppInForeground) {
      return;
    }
    _resumeDelayTimer = Timer(const Duration(seconds: 5), () {
      if (!mounted) return;
      _syncTimers();
    });
  }

  void _handleCardTap(LowonganModel currentFront) {
    if (widget.onViewJobTap != null) {
      widget.onViewJobTap!(currentFront);
    } else if (widget.onTap != null) {
      widget.onTap!();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autoPlayTimer?.cancel();
    _resumeDelayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = _effectiveItems;
    final len = list.length;
    final frontItem = list[_frontIndex % len];
    final middleItem = list[(_frontIndex + 1) % len];
    final backItem = list[(_frontIndex + 2) % len];

    return GestureDetector(
      onPanDown: (_) => _onTouchStart(),
      onPanCancel: _onTouchEnd,
      onPanUpdate: (details) {
        _dragAccumulated += details.delta;
      },
      onPanEnd: (details) {
        final vx = details.velocity.pixelsPerSecond.dx.abs();
        final vy = details.velocity.pixelsPerSecond.dy;
        final swipedUp = _dragAccumulated.dy < -24 || vy < -220;
        final swipedSide = _dragAccumulated.dx.abs() > 32 || vx > 250;
        if (swipedUp || swipedSide) {
          _rotateNext();
        }
        _onTouchEnd();
      },
      child: SizedBox(
        height: 178, // Tetap 178dp (29dp area stack atas + 149dp kartu depan)
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final rawT = _controller.value;
            final t = Curves.easeInOutCubic.transform(rawT);

            // 1. Kartu yang sedang di DEPAN -> bergerak ke BELAKANG (naik 29dp, skala 1.0 -> 0.89, warna biru -> #DDE6FB)
            final outgoingOffsetY = lerpDouble(29.0, 0.0, t)!;
            final outgoingScaleX = lerpDouble(1.0, 0.89, t)!;
            final outgoingScaleY = lerpDouble(1.0, 0.90, t)!;
            // Isi kartu yang pergi ke belakang memudar lebih dulu (opacity 0 dalam 200ms pertama = rawT 0..0.333)
            final outgoingContentOpacity =
                (1.0 - (rawT / 0.333)).clamp(0.0, 1.0);
            final outgoingTopColor = Color.lerp(
              const Color(0xFF0A2090),
              const Color(0xFFDDE6FB),
              t,
            )!;
            final outgoingBottomColor = Color.lerp(
              const Color(0xFF2F5FE8),
              const Color(0xFFDDE6FB),
              t,
            )!;

            // 2. Kartu LAPISAN TENGAH (#9DB5F1) -> maju ke DEPAN (turun 15dp -> 29dp, skala 0.95 -> 1.0, warna #9DB5F1 -> gradasi biru)
            final incomingOffsetY = lerpDouble(15.0, 29.0, t)!;
            final incomingScaleX = lerpDouble(0.95, 1.0, t)!;
            final incomingScaleY = lerpDouble(0.95, 1.0, t)!;
            // Isi kartu depan baru tampil dengan fade-in 300ms (paruh kedua animasi / saat mencapai posisi depan)
            final incomingContentOpacity =
                ((rawT - 0.50) / 0.50).clamp(0.0, 1.0);
            final incomingTopColor = Color.lerp(
              const Color(0xFF9DB5F1),
              const Color(0xFF0A2090),
              t,
            )!;
            final incomingBottomColor = Color.lerp(
              const Color(0xFF9DB5F1),
              const Color(0xFF2F5FE8),
              t,
            )!;

            // 3. Kartu LAPISAN PALING BELAKANG (#DDE6FB) -> maju ke LAPISAN TENGAH (#9DB5F1)
            final backOffsetY = lerpDouble(0.0, 15.0, t)!;
            final backScaleX = lerpDouble(0.89, 0.95, t)!;
            final backScaleY = lerpDouble(0.90, 0.95, t)!;
            final backColor = Color.lerp(
              const Color(0xFFDDE6FB),
              const Color(0xFF9DB5F1),
              t,
            )!;

            final backLayerWidget = _buildAnimatedLayer(
              key: ValueKey('back_${backItem.id}_$_frontIndex'),
              offsetY: backOffsetY,
              scaleX: backScaleX,
              scaleY: backScaleY,
              topColor: backColor,
              bottomColor: backColor,
              contentOpacity: 0.0,
              lowongan: backItem,
              showNotch: false,
              onTap: null,
            );

            final incomingFrontWidget = _buildAnimatedLayer(
              key: ValueKey('mid_${middleItem.id}_$_frontIndex'),
              offsetY: incomingOffsetY,
              scaleX: incomingScaleX,
              scaleY: incomingScaleY,
              topColor: incomingTopColor,
              bottomColor: incomingBottomColor,
              contentOpacity: incomingContentOpacity,
              lowongan: middleItem,
              showNotch: t > 0.35,
              onTap: () => _handleCardTap(middleItem),
            );

            final outgoingFrontWidget = _buildAnimatedLayer(
              key: ValueKey('front_${frontItem.id}_$_frontIndex'),
              offsetY: outgoingOffsetY,
              scaleX: outgoingScaleX,
              scaleY: outgoingScaleY,
              topColor: outgoingTopColor,
              bottomColor: outgoingBottomColor,
              contentOpacity: outgoingContentOpacity,
              lowongan: frontItem,
              showNotch: t < 0.65,
              onTap: () => _handleCardTap(frontItem),
            );

            // Saat t >= 0.45, kartu yang pergi ke belakang turun ke z-order terbawah,
            // dan kartu tengah naik ke z-order teratas.
            final children = t < 0.45
                ? <Widget>[
                    backLayerWidget,
                    incomingFrontWidget,
                    outgoingFrontWidget,
                  ]
                : <Widget>[
                    outgoingFrontWidget,
                    backLayerWidget,
                    incomingFrontWidget,
                  ];

            return Stack(
              clipBehavior: Clip.none,
              children: children,
            );
          },
        ),
      ),
    );
  }

  Widget _buildAnimatedLayer({
    required Key key,
    required double offsetY,
    required double scaleX,
    required double scaleY,
    required Color topColor,
    required Color bottomColor,
    required double contentOpacity,
    required LowonganModel lowongan,
    required bool showNotch,
    required VoidCallback? onTap,
  }) {
    return Positioned(
      key: key,
      top: offsetY,
      left: 0,
      right: 0,
      height: 149,
      child: Transform(
        alignment: Alignment.topCenter,
        transform: Matrix4.diagonal3Values(scaleX, scaleY, 1.0),
        child: LowonganCard(
          lowongan: lowongan,
          margin: EdgeInsets.zero,
          topGradientColor: topColor,
          bottomGradientColor: bottomColor,
          contentOpacity: contentOpacity,
          useNotchClipper: showNotch,
          onTap: onTap,
        ),
      ),
    );
  }
}

/// Kartu Lowongan Kerja (Job Card) TALENTA:
/// - Latar gradasi vertikal dari biru tua (#0A2090) di atas ke biru cerah (#2F5FE8) di bawah.
/// - Sudut sangat membulat (22 dp / 44px) dengan lekukan (notch) melengkung mulus di kanan bawah.
/// - Kiri atas: logo perusahaan di dalam lingkaran putih (48×48 dp / 96×96px).
/// - Di sebelah logo: nama perusahaan (putih, Inter medium 17dp / 34px) dan posisi (putih, regular 13dp / 26px).
/// - Tiga chip tag ("Figma", "Prototype", "Internship"): tinggi 25dp (50px), gap 9dp (18px),
///   pill putih opacity 10%, border putih opacity 40%, teks putih regular 11dp (22px).
/// - Kiri bawah: gaji ("Rp. 3.000.000 - 4.000.000/") putih medium 12dp (24px) + "Month" 8dp (16px) putih opacity 70%.
/// - Kanan bawah: tombol "View Job ↗" pill putih (92×29.5dp / 184×59px), bayangan lembut,
///   teks hitam semibold 13dp (26px) + ikon panah diagonal ↗ hitam tebal.
class LowonganCard extends StatelessWidget {
  final LowonganModel lowongan;
  final VoidCallback? onTap;
  final VoidCallback? onBookmarkTap;
  final EdgeInsetsGeometry margin;
  final Color topGradientColor;
  final Color bottomGradientColor;
  final double contentOpacity;
  final bool useNotchClipper;

  const LowonganCard({
    super.key,
    required this.lowongan,
    this.onTap,
    this.onBookmarkTap,
    this.margin = const EdgeInsets.only(bottom: 16),
    this.topGradientColor = const Color(0xFF0A2090),
    this.bottomGradientColor = const Color(0xFF2F5FE8),
    this.contentOpacity = 1.0,
    this.useNotchClipper = true,
  });

  @override
  Widget build(BuildContext context) {
    final tags = lowongan.tags.isNotEmpty
        ? lowongan.tags
        : <String>[
            lowongan.tipe,
            if (lowongan.durasi.isNotEmpty) lowongan.durasi,
          ];

    final cardBody = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: useNotchClipper ? null : BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                topGradientColor,
                bottomGradientColor,
              ],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(17, 15, 16, 13),
          child: Opacity(
            opacity: contentOpacity.clamp(0.0, 1.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Bagian Atas: Lingkaran Logo Putih 48×48 + Nama Perusahaan, Posisi & Chips
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCircularCompanyLogo(lowongan.logoTag),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 1),
                          // Nama Perusahaan (Putih, Inter medium 17dp / 34px)
                          Text(
                            lowongan.namaPerusahaan,
                            style: AppFonts.inter(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              height: 1.18,
                              letterSpacing: -0.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),

                          // Posisi Pekerjaan (Putih, regular 13dp / 26px)
                          Text(
                            lowongan.judul,
                            style: AppFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: Colors.white.withOpacity(0.95),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 9),

                          // Tiga Chip Tag Glassmorphism ("Figma", "Prototype", "Internship")
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const NeverScrollableScrollPhysics(),
                            child: Row(
                              children: tags
                                  .take(3)
                                  .map(
                                    (tag) => Padding(
                                      padding: const EdgeInsets.only(
                                        right: 9,
                                      ),
                                      child: _GlassChip(label: tag),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                // Kiri Bawah: Gaji + "/ Month"
                Padding(
                  padding: const EdgeInsets.only(right: 126),
                  child: RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: lowongan.gaji.endsWith('/')
                              ? '${lowongan.gaji} '
                              : '${lowongan.gaji}/ ',
                          style: AppFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                        TextSpan(
                          text: lowongan.periodeGaji,
                          style: AppFonts.inter(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w400,
                            color: Colors.white.withOpacity(0.70),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Container(
      margin: margin,
      height: 149,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 1. Badan Kartu Biru Gradasi dengan/tanpa Lekukan (Notch) di Kanan Bawah
          Positioned.fill(
            child: useNotchClipper
                ? ClipPath(
                    clipper: _NotchedJobCardClipper(),
                    child: cardBody,
                  )
                : cardBody,
          ),

          // 2. Kanan Bawah: Tombol "View Job ↗" Pill Putih (92×30dp / 184×59px)
          if (contentOpacity > 0.01)
            Positioned(
              right: 37,
              bottom: 0,
              child: Opacity(
                opacity: contentOpacity.clamp(0.0, 1.0),
                child: GestureDetector(
                  onTap: onTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'View Job',
                          style: AppFonts.inter(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF111111),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.north_east_rounded,
                          size: 15,
                          color: Color(0xFF111111),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCircularCompanyLogo(String? tag) {
    if (tag == 'bca' || tag == null) {
      return Container(
        width: 48,
        height: 48,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: ClipOval(
          child: Image.asset(
            'assets/images/bca_logo_circle.png',
            width: 48,
            height: 48,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, __, ___) => Center(
              child: Text(
                'BCA',
                style: AppFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF005BAA),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (tag == 'telkom') {
      return Container(
        width: 48,
        height: 48,
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Image.asset(
            'assets/images/telkom_logo.png',
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Text(
              'Telkom',
              style: TextStyle(fontSize: 9, color: Colors.red),
            ),
          ),
        ),
      );
    }

    return Container(
      width: 48,
      height: 48,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          tag.toUpperCase(),
          style: AppFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF0A2090),
          ),
        ),
      ),
    );
  }
}

class _GlassChip extends StatelessWidget {
  final String label;

  const _GlassChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 25,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: Colors.white.withOpacity(0.10),
        border: Border.all(
          color: Colors.white.withOpacity(0.40),
          width: 1,
        ),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: AppFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w400,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Kartu Lowongan Putih (White Job Listing Card)
/// (Sesuai frame acuan 880px / 2 = 440dp):
/// - Kartu: x48-832 (lebar 392dp / 784px), tinggi 154dp (308px), radius 16dp (32px), putih,
///   bayangan 0 4 20 rgba(0,0,0,.08) -> blur 10dp, offset (0, 2dp). Jarak antar kartu 24dp (48px).
/// - Logo: lingkaran putih 39×39dp (78×78px) di x16dp (32px), y11dp (22px), bayangan sangat tipis,
///   berisi logo perusahaan ("SOLU").
/// - Judul "Front-End Developer ( Internship )": x65.5dp (131px), tengah y22.5dp (45px), Inter medium 13dp (26px), #111111.
/// - Perusahaan "PT Solu Filantropi": x65.5dp (131px), tengah y39.5dp (79px), Inter regular 11dp (22px), #666666.
/// - Bookmark outline hitam tebal (±16×19dp / 32×38px) di x360dp (720px), y15dp (30px). Saat ditekan menjadi bookmark terisi.
/// - Pin lokasi outline abu-tua (±11dp / 22px) di x17dp (34px), teks "Jakarta Selatan, DKI Jakarta" di x32.5dp (65px),
///   tengah y63dp (126px), Inter regular 10dp (20px), #555555.
/// - Chip skill: tinggi 21dp (42px), lebar 60dp (120px), y77-98dp (154-196px), gap 10dp (20px), pill,
///   latar #0A2090, teks putih semibold 10dp (20px), rata tengah ("Laravel", "Next.js", "Figma").
/// - Garis pemisah 1px #D9D9D9, x15-377dp (30-754px), y108.5dp (217px).
/// - Footer, tengah y133.5dp (267px): ikon jam outline abu-tua (±14dp / 28px) di x16dp (32px),
///   teks "Batas : 17 Oktober 2026" di x37.5dp (75px), Inter regular 11dp (22px), #444444.
/// - Tombol "Detail Posisi": pill x297-377dp (80×27dp / 160×54px), gradasi vertikal tipis #1B3FC4 (atas)
///   ke #2F5FE8 (bawah), teks putih semibold 10.5dp (21px). Tepi kanan sejajar dengan garis pemisah.
/// - Jika batas waktu sudah lewat (isExpired), kartu ditampilkan redup (opacity 0.52).
class WhiteJobListingCard extends StatelessWidget {
  final LowonganModel lowongan;
  final VoidCallback? onTap;
  final VoidCallback? onBookmarkTap;
  final bool? isExpiredOverride;

  const WhiteJobListingCard({
    super.key,
    required this.lowongan,
    this.onTap,
    this.onBookmarkTap,
    this.isExpiredOverride,
  });

  bool get _isExpired {
    if (isExpiredOverride != null) return isExpiredOverride!;
    final lower = lowongan.batasWaktu.toLowerCase();
    return lower.contains('berakhir') ||
        lower.contains('expired') ||
        lower.contains('ditutup') && lower.startsWith('0 ');
  }

  @override
  Widget build(BuildContext context) {
    final skills = lowongan.tags.isNotEmpty
        ? lowongan.tags
        : const <String>['Laravel', 'Next.js', 'Figma'];
    final deadlineText = lowongan.batasWaktu.startsWith('Batas')
        ? lowongan.batasWaktu
        : 'Batas : 17 Oktober 2026';

    return Opacity(
      opacity: _isExpired ? 0.52 : 1.0,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        constraints: const BoxConstraints(minHeight: 154),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFD6DFF0), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 11, 15, 13.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Baris Atas: Logo Bulat 39×39 di (x32, y22) + Judul (y45) & Perusahaan (y79) + Bookmark (x720, y30)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCompanyAvatar(lowongan.logoTag),
                      const SizedBox(width: 10.5),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lowongan.judul,
                                style: AppFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF111111),
                                  height: 1.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3.5),
                              Text(
                                lowongan.namaPerusahaan,
                                style: AppFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF666666),
                                  height: 1.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onBookmarkTap,
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4, right: 1),
                          child: Icon(
                            lowongan.isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: lowongan.isBookmarked
                                ? const Color(0xFF0A2090)
                                : const Color(0xFF111111),
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 7.5),

                  // 2. Lokasi: Pin outline abu-tua di x34 + teks di x65, tengah y126 (#555555, regular 10dp / 20px)
                  Padding(
                    padding: const EdgeInsets.only(left: 1),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 12.5,
                          color: Color(0xFF555555),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            lowongan.lokasi.isNotEmpty
                                ? lowongan.lokasi
                                : 'Jakarta Selatan, DKI Jakarta',
                            style: AppFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF555555),
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 7.5),

                  // 3. Chip Skill: tinggi 22dp, lebar menyesuaikan label agar tidak terpotong
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: skills.take(3).map((skill) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Container(
                            constraints: const BoxConstraints(minWidth: 60),
                            height: 22,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A2090),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              skill,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              style: AppFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 10.5),

                  // 4. Garis Pemisah 1px #D9D9D9 (x30-754 -> sejajar tepi kanan tombol Detail Posisi)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFD9D9D9),
                  ),

                  const SizedBox(height: 10),

                  // 5. Footer (tengah y267): Ikon Jam + "Batas : 17 Oktober 2026" & Tombol Pill "Detail Posisi"
                  //    (80×27dp / 160×54px, gradasi vertikal #1B3FC4 ke #2F5FE8, teks putih semibold 10.5dp / 21px)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.access_time_rounded,
                              size: 14,
                              color: Color(0xFF444444),
                            ),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                deadlineText,
                                style: AppFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF444444),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onTap,
                        child: Container(
                          width: 80,
                          height: 27,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xFF1B3FC4),
                                Color(0xFF2F5FE8),
                              ],
                            ),
                          ),
                          child: Text(
                            'Detail Posisi',
                            style: AppFonts.inter(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompanyAvatar(String? tag) {
    final label = (tag == null || tag.isEmpty || tag == 'solu')
        ? 'SOLU'
        : tag.toUpperCase();
    return Container(
      width: 39,
      height: 39,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFFEEEEEE),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      child: Center(
        child: Text(
          label,
          style: AppFonts.inter(
            fontSize: 8.5,
            fontWeight: FontWeight.w500,
            fontStyle: FontStyle.italic,
            letterSpacing: 1.4,
            color: const Color(0xFF1E293B),
          ),
        ),
      ),
    );
  }
}

/// CustomClipper untuk membuat bentuk kartu dengan sudut membulat 22 dp
/// dan lekukan (notch) melengkung mulus di sudut kanan bawah tempat tombol "View Job ↗" berada.
class _NotchedJobCardClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    const r = 22.0;

    // Koordinat lekukan (notch) di kanan bawah (sesuai x556-758 pada kartu x56-824)
    final notchLeft = w - 134.0;
    final notchRight = w - 33.0;
    final notchTop = h - 34.0;

    final path = Path();
    // Mulai dari sudut kiri atas
    path.moveTo(0, r);
    path.quadraticBezierTo(0, 0, r, 0);

    // Garis atas ke sudut kanan atas
    path.lineTo(w - r, 0);
    path.quadraticBezierTo(w, 0, w, r);

    // Garis kanan turun ke tab kecil di sebelah kanan notch
    path.lineTo(w, h - 16);
    path.quadraticBezierTo(w, h, w - 11, h);

    // Masuk ke dinding kanan notch dengan kurva mulus
    path.quadraticBezierTo(notchRight, h, notchRight, h - 12);
    path.lineTo(notchRight, notchTop + 14);
    path.quadraticBezierTo(notchRight, notchTop, notchRight - 14, notchTop);

    // Atap horizontal notch ke kiri
    path.lineTo(notchLeft + 14, notchTop);
    path.quadraticBezierTo(notchLeft, notchTop, notchLeft, notchTop + 14);

    // Turun dari dinding kiri notch ke dasar kartu dengan kurva mulus
    path.lineTo(notchLeft, h - 12);
    path.quadraticBezierTo(notchLeft, h, notchLeft - 14, h);

    // Garis bawah ke sudut kiri bawah
    path.lineTo(r, h);
    path.quadraticBezierTo(0, h, 0, h - r);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

