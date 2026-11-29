import 'package:flutter/material.dart';

import '../../../../core/app_fonts.dart';

class BannerCard extends StatelessWidget {
  final VoidCallback? onMulaiTap;

  const BannerCard({
    super.key,
    this.onMulaiTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF2C64E8),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2C64E8).withOpacity(0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Gelombang kurva organik berlapis presisi sesuai screenshot Figma
            Positioned.fill(
              child: CustomPaint(
                painter: _FigmaWavePainter(),
              ),
            ),

            // Konten Teks dan Tombol di sisi kiri
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Siap Berkembang?',
                    style: AppFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: Text(
                      'Ikuti tes Psikotes kesiapan kerja dan temukan potensi terbaikmu',
                      style: AppFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withOpacity(0.92),
                        height: 1.35,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Tombol "Mulai Sekarang"
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      onTap: onMulaiTap,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Text(
                          'Mulai Sekarang',
                          style: AppFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2C64E8),
                          ),
                        ),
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
}

/// CustomPainter untuk menggambar 4 layer gelombang kurva organik persis Figma
class _FigmaWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    // Layer 1: Ambient Underlay Wave (Gelombang lembut dasar)
    final pathAmbient = Path()
      ..moveTo(size.width * 0.44, size.height)
      ..cubicTo(
        size.width * 0.54, size.height * 0.75,
        size.width * 0.65, size.height * 0.52,
        size.width * 0.78, size.height * 0.42,
      )
      ..cubicTo(
        size.width * 0.88, size.height * 0.32,
        size.width * 0.95, size.height * 0.24,
        size.width, size.height * 0.20,
      )
      ..lineTo(size.width, size.height)
      ..close();

    final paintAmbient = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [
          const Color(0xFF4D89F8).withOpacity(0.35),
          const Color(0xFF88BEFD).withOpacity(0.40),
        ],
      ).createShader(rect);

    canvas.drawPath(pathAmbient, paintAmbient);

    // Layer 2: Lower Flowing Wave (Pita gelombang bawah bergelombang)
    final pathWave1 = Path()
      ..moveTo(size.width * 0.48, size.height)
      ..cubicTo(
        size.width * 0.58, size.height * 0.78,
        size.width * 0.66, size.height * 0.50,
        size.width * 0.74, size.height * 0.48,
      )
      ..cubicTo(
        size.width * 0.82, size.height * 0.46,
        size.width * 0.90, size.height * 0.40,
        size.width, size.height * 0.36,
      )
      ..lineTo(size.width, size.height)
      ..close();

    final paintWave1 = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [
          const Color(0xFF5A95FA).withOpacity(0.45),
          const Color(0xFF8ABEFD).withOpacity(0.55),
        ],
      ).createShader(rect);

    canvas.drawPath(pathWave1, paintWave1);

    // Garis sorot lembut di puncak Layer 2
    final strokeWave1 = Path()
      ..moveTo(size.width * 0.48, size.height)
      ..cubicTo(
        size.width * 0.58, size.height * 0.78,
        size.width * 0.66, size.height * 0.50,
        size.width * 0.74, size.height * 0.48,
      )
      ..cubicTo(
        size.width * 0.82, size.height * 0.46,
        size.width * 0.90, size.height * 0.40,
        size.width, size.height * 0.36,
      );

    canvas.drawPath(
      strokeWave1,
      Paint()
        ..color = Colors.white.withOpacity(0.20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Layer 3: Diagonal Rising Wave (Pita gelombang diagonal yang naik tajam ke kanan atas)
    final pathWave2 = Path()
      ..moveTo(size.width * 0.60, size.height)
      ..cubicTo(
        size.width * 0.69, size.height * 0.68,
        size.width * 0.77, size.height * 0.45,
        size.width * 0.84, size.height * 0.28,
      )
      ..cubicTo(
        size.width * 0.89, size.height * 0.14,
        size.width * 0.95, size.height * 0.05,
        size.width, 0,
      )
      ..lineTo(size.width, size.height)
      ..close();

    final paintWave2 = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [
          const Color(0xFF6DA6FB).withOpacity(0.42),
          const Color(0xFF9FC8FD).withOpacity(0.60),
        ],
      ).createShader(rect);

    canvas.drawPath(pathWave2, paintWave2);

    // Garis sorot lembut di puncak Layer 3
    final strokeWave2 = Path()
      ..moveTo(size.width * 0.60, size.height)
      ..cubicTo(
        size.width * 0.69, size.height * 0.68,
        size.width * 0.77, size.height * 0.45,
        size.width * 0.84, size.height * 0.28,
      )
      ..cubicTo(
        size.width * 0.89, size.height * 0.14,
        size.width * 0.95, size.height * 0.05,
        size.width, 0,
      );

    canvas.drawPath(
      strokeWave2,
      Paint()
        ..color = Colors.white.withOpacity(0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Layer 4: Top-right Corner Crest (Puncak gelombang di sudut kanan atas)
    final pathTop = Path()
      ..moveTo(size.width * 0.84, 0)
      ..cubicTo(
        size.width * 0.90, size.height * 0.12,
        size.width * 0.94, size.height * 0.22,
        size.width, size.height * 0.20,
      )
      ..lineTo(size.width, 0)
      ..close();

    final paintTop = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFFBFDBFE).withOpacity(0.48),
          const Color(0xFF93C5FD).withOpacity(0.25),
        ],
      ).createShader(rect);

    canvas.drawPath(pathTop, paintTop);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
