import 'package:flutter/material.dart';

import '../../../../core/app_fonts.dart';

/// Komponen Header Beranda TALENTA (Mobile Portrait, Acuan 880px / 2 = 440dp):
/// 1. Avatar bulat 50×50dp (100×100px) di x24dp (48px), foto crop wajah.
/// 2. Teks tengah, rata tengah: "My Location" (Inter regular 11dp / 22px, #7A7F8C),
///    di bawahnya ikon navigasi biru #2F6BE8 (13dp / 26px) + "Bogor, Jawa Barat" (Inter semibold 13dp / 26px, #111111).
/// 3. Tombol lonceng: lingkaran putih 46×46dp (92×92px), bayangan lembut 0 2 8 rgba(0,0,0,.10),
///    ikon lonceng outline hitam tebal di tengah, titik biru #2F6BE8 berdiameter 7dp (14px) di pojok kanan atas lonceng.
class HeaderSection extends StatelessWidget {
  final String namaSiswa;
  final String lokasi;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onLocationTap;
  final int unreadCount;

  const HeaderSection({
    super.key,
    this.namaSiswa = 'El',
    this.lokasi = 'Bogor, Jawa Barat',
    this.onNotificationTap,
    this.onProfileTap,
    this.onLocationTap,
    this.unreadCount = 0,
  });

  Widget _buildAvatar() {
    final isCustomUser = namaSiswa.trim().isNotEmpty && namaSiswa != 'El';
    final initials = namaSiswa
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    if (isCustomUser) {
      return Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: const Color(0xFFE8F1FD),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF2563EB), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          initials.isNotEmpty ? initials : 'U',
          style: AppFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2563EB),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/home_avatar.png',
          width: 50,
          height: 50,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.high,
          errorBuilder: (_, __, ___) => Container(
            width: 50,
            height: 50,
            color: const Color(0xFFE2E8F0),
            child: const Icon(
              Icons.person,
              color: Color(0xFF0A2090),
              size: 28,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCustomUser = namaSiswa.trim().isNotEmpty && namaSiswa != 'El';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 1. Avatar Profil Bulat 50×50dp di Kiri (Otomatis inisial nama jika akun pengguna baru)
        GestureDetector(
          onTap: onProfileTap,
          child: _buildAvatar(),
        ),

        const SizedBox(width: 12),

        // 2. Tengah: Sapaan Nama / "My Location" + Ikon Navigasi Biru (#2F6BE8) + Lokasi
        Expanded(
          child: GestureDetector(
            onTap: onLocationTap,
            behavior: HitTestBehavior.opaque,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isCustomUser ? 'Halo, $namaSiswa 👋' : 'My Location',
                  style: AppFonts.inter(
                    fontSize: 11,
                    fontWeight: isCustomUser ? FontWeight.w600 : FontWeight.w400,
                    color: isCustomUser ? const Color(0xFF2563EB) : const Color(0xFF7A7F8C),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Transform.rotate(
                      angle: 0.65,
                      child: const Icon(
                        Icons.navigation_rounded,
                        size: 14,
                        color: Color(0xFF2F6BE8),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        lokasi,
                        style: AppFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF111111),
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

        const SizedBox(width: 12),

        // 3. Tombol Notifikasi di Kanan: Lingkaran putih 46×46dp (92×92px)
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: NotificationCircleButton(
            onTap: onNotificationTap,
            unreadCount: unreadCount,
          ),
        ),
      ],
    );
  }
}

/// Tombol Notifikasi:
/// Lingkaran putih 46×46dp (92×92px @2x), bayangan lembut 0 2 8 rgba(0,0,0,.10),
/// ikon lonceng outline hitam tebal di tengah, dan titik biru #2F6BE8 berdiameter 7dp (14px)
/// di pojok kanan atas lonceng.
class NotificationCircleButton extends StatelessWidget {
  final VoidCallback? onTap;
  final bool hasUnread;
  final int unreadCount;

  const NotificationCircleButton({
    super.key,
    this.onTap,
    this.hasUnread = false,
    this.unreadCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.10),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  color: Color(0xFF111111),
                  size: 25,
                ),
                if (unreadCount <= 0 && hasUnread)
                  Positioned(
                    top: 11,
                    right: 11,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF2F6BE8),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (unreadCount > 0)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                alignment: Alignment.center,
                child: Text(
                  unreadCount > 9 ? '9+' : '$unreadCount',
                  style: AppFonts.inter(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.0,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Komponen 3: Lingkaran putih bayangan lembut (Soft Shadow White Circle)
/// Dipakai sebagai tombol aksi atau wadah ikon tambahan (misalnya pencarian atau filter).
class SoftWhiteCircleButton extends StatelessWidget {
  final Widget? child;
  final VoidCallback? onTap;
  final double size;

  const SoftWhiteCircleButton({
    super.key,
    this.child,
    this.onTap,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 14,
              spreadRadius: 1,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(child: child),
      ),
    );
  }
}

