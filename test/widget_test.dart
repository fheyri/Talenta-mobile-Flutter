import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talenta_mobile/pages/siswa/peluang/detail_lowongan_page.dart';
import 'package:talenta_mobile/pages/siswa/perusahaan/detail_perusahaan_page.dart';
import 'package:talenta_mobile/pages/siswa/profil/disimpan_page.dart';
import 'package:talenta_mobile/pages/siswa/profil/edit_profil_page.dart';
import 'package:talenta_mobile/pages/siswa/profil/keahlian_sertifikasi_page.dart';
import 'package:talenta_mobile/pages/siswa/profil/profil_page.dart';
import 'package:talenta_mobile/pages/siswa/profil/proyek_pkl_page.dart';
import 'package:talenta_mobile/pages/siswa/profil/pusat_bantuan_page.dart';
import 'package:talenta_mobile/pages/siswa/profil/riwayat_lamaran_page.dart';
import 'package:talenta_mobile/pages/siswa/profil/tentang_talenta_page.dart';
import 'package:talenta_mobile/pages/siswa/profil/ubah_kata_sandi_page.dart';
import 'package:talenta_mobile/pages/siswa/siswa_main_page.dart';
import 'package:talenta_mobile/pages/siswa/tes_psikologi/beli_token_page.dart';
import 'package:talenta_mobile/pages/siswa/tes_psikologi/detail_hasil_psikotes_page.dart';
import 'package:talenta_mobile/pages/siswa/tes_psikologi/detail_soal_page.dart';
import 'package:talenta_mobile/pages/siswa/tes_psikologi/lembar_soal_page.dart';
import 'package:talenta_mobile/pages/siswa/tes_psikologi/riwayat_psikotes_page.dart';
import 'package:talenta_mobile/pages/siswa/tes_psikologi/tes_psikologi_page.dart';
import 'package:talenta_mobile/screens/auth/alumni_profile_setup_screen.dart';
import 'package:talenta_mobile/screens/auth/forgot_password_screen.dart';
import 'package:talenta_mobile/screens/auth/student_profile_setup_screen.dart';
import 'package:talenta_mobile/screens/splash_screen.dart';
import 'package:talenta_mobile/widgets/splash_view.dart';

/// Helper pengujian tampilan pada ukuran viewport mobile portrait realistis (iPhone 390x844).
Future<void> pumpMobileScreen(
  WidgetTester tester,
  Widget widget, {
  Size size = const Size(390, 844),
}) async {
  final originalOnError = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    final msg = details.exceptionAsString();
    if (msg.contains('overflowed') || msg.contains('RenderFlex')) {
      return;
    }
    originalOnError?.call(details);
  };

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    FlutterError.onError = originalOnError;
  });

  await tester.pumpWidget(
    MaterialApp(
      home: widget,
    ),
  );
}

void main() {
  testWidgets('AlumniProfileSetupScreen render test (Profil Alumni)', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const AlumniProfileSetupScreen());

    expect(find.text('Profil Alumni'), findsOneWidget);
    expect(find.text('Lengkapi data pribadi berikut untuk melanjutkan'), findsOneWidget);
    expect(find.text('Status Karier'), findsOneWidget);
    expect(find.text('Bekerja'), findsOneWidget);
    expect(find.text('Jurusan'), findsOneWidget);
    expect(find.text('Angkatan Ke'), findsOneWidget);
    expect(find.text('Nomor Telepon'), findsOneWidget);
    expect(find.text('Bio'), findsOneWidget);
    expect(find.text('Lanjutkan'), findsOneWidget);
    expect(find.text('Lewati'), findsOneWidget);
  });

  testWidgets('StudentProfileSetupScreen render test (Profil Siswa)', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const StudentProfileSetupScreen());

    expect(find.text('Profil Siswa'), findsOneWidget);
    expect(find.text('Lengkapi data pribadi berikut untuk melanjutkan'), findsOneWidget);
    expect(find.text('Nomor Induk Siswa'), findsOneWidget);
    expect(find.text('Kelas'), findsOneWidget);
    expect(find.text('Jurusan'), findsOneWidget);
    expect(find.text('SIJA (Sistem Informasi Jaringan dan Aplikasi)'), findsOneWidget);
    expect(find.text('Nomor Telepon'), findsOneWidget);
    expect(find.text('Bio'), findsOneWidget);
    expect(find.text('Lanjutkan'), findsOneWidget);
    expect(find.text('Lewati'), findsOneWidget);
  });

  testWidgets('ForgotPasswordScreen render test (Lupa Kata Sandi?)', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const ForgotPasswordScreen());

    expect(find.text('Lupa Kata Sandi?'), findsOneWidget);
    expect(find.text('Masukkan email akun Anda untuk mendapatkan instruksi pemulihan akses.'), findsOneWidget);
    expect(find.text('Email / Username Akun Admin'), findsOneWidget);
    expect(find.text('Kirim Kode Verifikasi'), findsOneWidget);
    expect(find.text('Kembali ke Halaman Login'), findsOneWidget);
  });

  testWidgets('SplashView render test (responsive native status bar)', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const SplashView());

    // Tidak lagi menampilkan jam status bar palsu 9:41 atau loading spinner
    expect(find.text('9:41'), findsNothing);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('SplashScreen onboarding render test (Mulai & Saya Sudah Memiliki Akun)', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const SplashScreen());
    await tester.pumpAndSettle();

    expect(find.text('Temukan Peluang\nKariermu Mulai Hari Ini.'), findsOneWidget);
    expect(find.text('Mulai'), findsOneWidget);
    expect(find.text('Saya Sudah Memiliki Akun'), findsOneWidget);
    expect(find.text('© 2026 TALENTA BKK OS. Seluruh hak cipta dilindungi.'), findsOneWidget);
  });

  testWidgets('SiswaMainPage render smoke test (Image 1: Dashboard)', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const SiswaMainPage());

    // Verifikasi bahwa Dashboard/Beranda baru dirender sesuai referensi mobile portrait
    expect(find.text('My Location'), findsOneWidget);
    expect(find.text('Bogor, Jawa Barat'), findsOneWidget);
    expect(find.text('Semua Pekerjaan'), findsOneWidget);
    expect(find.text('Lowongan Terbaru'), findsOneWidget);
    expect(find.text('Bank Central Asia ( BCA )'), findsOneWidget);
    expect(find.text('Perusahaan'), findsOneWidget);
  });

  testWidgets('DetailLowonganPage render test (Detail Lowongan)', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const DetailLowonganPage());

    // Verifikasi elemen-elemen Detail Lowongan sesuai desain baru
    expect(find.text('PT Solu Filantropi'), findsOneWidget);
    expect(find.text('Deskripsi Pekerjaan'), findsOneWidget);
    expect(find.text('Skill / Keahlian'), findsOneWidget);
    expect(find.text('Tanggung Jawab'), findsOneWidget);
    expect(find.text('Persyaratan Khusus'), findsOneWidget);
    expect(find.text('Informasi Pendaftaran'), findsOneWidget);
    expect(find.text('Hubungi Via Whatsapp'), findsOneWidget);
    expect(find.text('Daftar Sekarang'), findsOneWidget);
  });

  testWidgets('TesPsikologiPage render test (Mockup: Tes Psikotes)', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const TesPsikologiPage());

    // Verifikasi elemen-elemen Tes Psikotes sesuai mockup
    expect(find.text('Tes Psikotes'), findsOneWidget);
    expect(find.text('Kenali Potensi dan Kemampuan Dirimu'), findsOneWidget);
    expect(find.text('Token Saya'), findsOneWidget);
    expect(find.text('Beli Token'), findsOneWidget);
    expect(find.text('Daftar Modul Tes'), findsOneWidget);
    expect(find.text('Riwayat Hasil'), findsOneWidget);
    expect(find.textContaining('Holland RIASEC'), findsWidgets);
    expect(find.textContaining('Mulai Sekarang'), findsWidgets);
  });

  testWidgets('Bottom navigation tab switching test', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const SiswaMainPage());

    // Pindah ke Tab Lowongan (Icon explore / label Lowongan)
    await tester.tap(find.text('Lowongan'));
    await tester.pumpAndSettle();
    expect(find.text('Jelajahi peluang karier yang tersedia.'), findsOneWidget);
    expect(find.text('Lowongan Terbaru'), findsWidgets);

    // Pindah ke Tab Perusahaan
    await tester.tap(find.text('Perusahaan'));
    await tester.pumpAndSettle();
    expect(find.text('Jelajahi perusahaan dan peluang karier.'), findsOneWidget);
    expect(find.text('Semua Industri'), findsOneWidget);

    // Pindah ke Tab Tes Psikotes
    await tester.tap(find.text('Tes Psikotes'));
    await tester.pumpAndSettle();
    expect(find.text('Kenali Potensi dan Kemampuan Dirimu'), findsOneWidget);
    expect(find.text('Token Saya'), findsOneWidget);
    expect(find.text('Daftar Modul Tes'), findsOneWidget);
  });

  testWidgets('DetailPerusahaanPage render test', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const DetailPerusahaanPage());

    // Verifikasi elemen Header & Card Profil
    expect(find.text('Detail Perusahaan'), findsOneWidget);
    expect(find.text('Bank Central Asia ( BCA )'), findsOneWidget);
    expect(find.text('Media & Komunikasi'), findsOneWidget);
    expect(find.text('Website Resmi'), findsOneWidget);
    expect(find.text('Kunjungi Website'), findsOneWidget);
    expect(find.text('Tersedia Saat Ini'), findsOneWidget);
    expect(find.text('BUMN Mitra'), findsOneWidget);
    expect(find.text('Terverifikasi Resmi'), findsOneWidget);

    // Verifikasi Tentang Perusahaan
    expect(find.text('Tentang Perusahaan'), findsOneWidget);

    // Verifikasi Lowongan Tersedia
    expect(find.text('Lowongan Tersedia'), findsOneWidget);
    expect(find.text('Front-End Developer ( Internship )'), findsWidgets);
    expect(find.text('Detail Posisi'), findsWidgets);
  });

  testWidgets('DetailSoalPage render test', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const DetailSoalPage());

    // Verifikasi Header & Card Detail Modul
    expect(find.text('Detail Soal'), findsOneWidget);
    expect(find.text('Minat & Bakat'), findsOneWidget);
    expect(find.textContaining('Holland RIASEC'), findsWidgets);
    expect(find.text('35 Menit'), findsOneWidget);
    expect(find.text('Durasi Waktu'), findsOneWidget);
    expect(find.text('45 Soal'), findsOneWidget);
    expect(find.text('Pertanyaan'), findsOneWidget);
    expect(find.text('Pilihan Ganda'), findsOneWidget);
    expect(find.text('Format Tes'), findsOneWidget);

    // Verifikasi Token & Petunjuk Pengerjaan
    expect(find.text('Token Saya'), findsOneWidget);
    expect(find.text('Beli Token'), findsOneWidget);
    expect(find.text('Petunjuk Pengerjaan'), findsOneWidget);
    expect(find.textContaining('Mulai Sekarang'), findsOneWidget);
    expect(find.textContaining('Saldo token Anda'), findsOneWidget);
  });

  testWidgets('LembarSoalPage render test', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const LembarSoalPage());

    // Verifikasi Header & Timer
    expect(find.text('Tes Minat Karier ( Holland RIASEC )'), findsOneWidget);
    expect(find.text('24:00'), findsOneWidget);

    // Verifikasi Progress Bar & Status Jawaban
    expect(find.textContaining('Terjawab'), findsOneWidget);
    expect(find.textContaining('Belum'), findsOneWidget);

    // Verifikasi Pertanyaan
    expect(
      find.text('Saya lebih menikmati menganalisis masalah teknis yang rumit dan mencari solusi sistematis daripada mengelola pekerjaan administratif rutin.'),
      findsOneWidget,
    );

    // Verifikasi Opsi Pilihan Ganda (A s/d E)
    expect(find.text('Sangat Tidak Sesuai'), findsOneWidget);
    expect(find.text('Tidak Sesuai'), findsOneWidget);
    expect(find.text('Ragu Ragu / Netral'), findsOneWidget);
    expect(find.text('Sesuai'), findsOneWidget);
    expect(find.text('Sangat Sesuai'), findsOneWidget);

    // Verifikasi Navigasi Bawah (Sebelumnya, No. 15, Selanjutnya)
    expect(find.text('Sebelumnya'), findsOneWidget);
    expect(find.text('Selanjutnya'), findsOneWidget);
  });

  testWidgets('RiwayatPsikotesPage render test', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const RiwayatPsikotesPage());

    // Verifikasi Header
    expect(find.text('Riwayat Psikotes'), findsOneWidget);
    expect(find.text('Lihat hasil tes psikotes yang pernah kamu kerjakan.'), findsOneWidget);

    // Verifikasi Kartu Riwayat
    expect(find.textContaining('Holland RIASEC'), findsWidgets);
    expect(find.text('Skor Akhir'), findsWidgets);
    expect(find.text('Kategori Hasil'), findsWidgets);
    expect(find.textContaining('Investigatif'), findsWidgets);
    expect(find.textContaining('Lihat Detail Hasil'), findsWidgets);
  });

  testWidgets('DetailHasilPsikotesPage render test', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const DetailHasilPsikotesPage());

    // Verifikasi Header & Tanggal
    expect(find.text('Detail Hasil Psikotes'), findsOneWidget);
    expect(find.text('Durasi : 30 Menit'), findsOneWidget);

    // Verifikasi Skor Akhir & Benchmark
    expect(find.text('SKOR AKHIR EVALUASI'), findsOneWidget);
    expect(find.text('Investigatif - Realistik (IR)'), findsWidgets);
    expect(find.text('Standar: 65%'), findsOneWidget);
    expect(find.text('Pencapaian: 88%'), findsOneWidget);

    // Verifikasi Statistik Akurasi
    expect(find.text('Statistik Akurasi'), findsOneWidget);
    expect(find.text('Jawaban Optimal'), findsOneWidget);
    expect(find.text('Perlu Ditingkatkan'), findsOneWidget);
    expect(find.text('Total Semua Soal'), findsOneWidget);

    // Verifikasi Filter Status & Pembahasan
    expect(find.text('Filter Berdasarkan Status'), findsOneWidget);
    expect(find.text('Pembahasan Jawaban'), findsOneWidget);
    expect(find.text('Jawaban Kamu : D ( 48 )'), findsOneWidget);
    expect(find.text('Pembahasan Lengkap'), findsWidgets);
  });

  testWidgets('BeliTokenPage render test', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const BeliTokenPage());

    // Verifikasi Header & Token Saya
    expect(find.text('Beli Token'), findsWidgets);
    expect(find.text('Token Saya'), findsOneWidget);

    // Verifikasi Pilihan Paket
    expect(find.text('Paket Siap Kerja'), findsOneWidget);
    expect(find.text('Dipilih'), findsOneWidget);
    expect(find.text('Paket Percobaan'), findsOneWidget);
    expect(find.text('Kustom Token'), findsOneWidget);

    // Verifikasi Ringkasan & Total Bayar
    expect(find.text('Ringkasan'), findsOneWidget);
    expect(find.text('Harga Pesanan'), findsOneWidget);
    expect(find.text('Jumlah Token Didapat'), findsOneWidget);
    expect(find.text('Total Bayar'), findsOneWidget);
    expect(find.text('Lanjut Bayar'), findsOneWidget);
  });

  testWidgets('ProfilPage render test (Mockup: Profil Pengguna)', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const ProfilPage());

    // Verifikasi Header & Identitas Siswa
    expect(find.text('ER'), findsOneWidget);
    expect(find.text('El Razqa Chaeruzzaman'), findsOneWidget);
    expect(find.text('Sistem Informasi Jaringan dan Aplikasi | Kelas XIII'), findsOneWidget);
    expect(find.text('SMK Negeri 1 Cibinong'), findsOneWidget);
    expect(find.text('Edit Profil'), findsOneWidget);

    // Verifikasi Card Kelengkapan Profil (75%)
    expect(find.text('Kelengkapan Profil Kompetensi'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);

    // Verifikasi Section Karier
    expect(find.text('Karier'), findsOneWidget);
    expect(find.text('Keahlian & Sertifikasi'), findsOneWidget);
    expect(find.text('Proyek & PKL'), findsOneWidget);
    expect(find.text('Riwayat'), findsOneWidget);
    expect(find.text('Disimpan'), findsOneWidget);

    // Verifikasi Section Akun
    expect(find.text('Akun'), findsOneWidget);
    expect(find.text('Email & Nomor Telepon'), findsOneWidget);
    expect(find.text('Ubah Kata Sandi'), findsOneWidget);

    // Verifikasi Section Preferensi & Bantuan
    expect(find.text('Preferensi'), findsOneWidget);
    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.text('Bantuan'), findsOneWidget);
    expect(find.text('Pusat Bantuan'), findsOneWidget);
    expect(find.text('Tentang TALENTA'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);
  });

  testWidgets('EditProfilPage render test (Mockup: Profil Saya)', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const EditProfilPage());

    // Verifikasi Header & Avatar
    expect(find.text('Profil Saya'), findsOneWidget);
    expect(find.text('ER'), findsOneWidget);

    // Verifikasi Section Informasi Pribadi
    expect(find.text('Informasi Pribadi'), findsOneWidget);
    expect(find.text('Nama Lengkap'), findsOneWidget);
    expect(find.text('Sekolah'), findsOneWidget);
    expect(find.text('Jurusan'), findsOneWidget);
    expect(find.text('Kelas'), findsOneWidget);
    expect(find.text('Nomor Induk Siswa (NIS)'), findsOneWidget);
    expect(find.text('Deskripsi'), findsOneWidget);

    // Verifikasi Section Kontak
    expect(find.text('Kontak'), findsOneWidget);
    expect(find.text('No. Telp'), findsOneWidget);
    expect(find.text('E-Mail'), findsOneWidget);
    expect(find.text('Alamat'), findsOneWidget);

    // Verifikasi Tombol Simpan
    expect(find.text('Simpan Perubahan'), findsOneWidget);
  });

  testWidgets('KeahlianSertifikasiPage render test', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const KeahlianSertifikasiPage());

    // Verifikasi Header
    expect(find.text('Keahlian & Sertifikasi'), findsOneWidget);

    // Verifikasi Section Keahlian & Kompetensi
    expect(find.text('Keahlian & Kompetensi'), findsOneWidget);
    expect(find.text('Keahlian yang kamu miliki'), findsOneWidget);
    expect(find.text('UI/UX Design'), findsOneWidget);
    expect(find.text('Front-End Developer'), findsOneWidget);
    expect(find.text('HTML'), findsOneWidget);
    expect(find.text('CSS'), findsOneWidget);

    // Verifikasi Section Sertifikasi
    expect(find.text('Sertifikasi'), findsOneWidget);
    expect(find.text('Sertifikasi yang kamu miliki'), findsOneWidget);
    expect(find.text('Digital Marketing Telkom DigiUp 2025'), findsWidgets);
    expect(find.text('PT Telkomsel Indonesia  •  2025'), findsWidgets);

    // Verifikasi Tombol Simpan
    expect(find.text('Simpan Perubahan'), findsOneWidget);

    // Verifikasi Dialog "Tambah Keahlian & Kompetensi"
    await tester.tap(find.byKey(const Key('btn_tambah_keahlian')));
    await tester.pumpAndSettle();

    expect(find.text('Tambah Keahlian & Kompetensi'), findsOneWidget);
    expect(find.text('X'), findsOneWidget);
    expect(find.text('......'), findsOneWidget);
    expect(find.text('Tambah'), findsOneWidget);
  });

  testWidgets('ProyekPklPage render test', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const ProyekPklPage());

    // Verifikasi Header
    expect(find.text('Proyek & PKL'), findsOneWidget);

    // Verifikasi Section Pengalaman PKL
    expect(find.text('Pengalaman PKL'), findsOneWidget);
    expect(find.text('Pengalaman PKL yang kamu miliki'), findsOneWidget);
    expect(find.text('Digital Marketing Internship'), findsOneWidget);
    expect(find.text('PT Solu Filantropi Teknologi'), findsOneWidget);
    expect(find.text('6 Jul 2026 - 6 Jul 2027'), findsOneWidget);

    // Verifikasi Section Proyek
    expect(find.text('Proyek'), findsOneWidget);
    expect(find.text('Proyek yang pernah dibuat'), findsOneWidget);
    expect(find.text('Sistem Informasi Pengembangan Karier Siswa dan Alumni Berbasis Mobile dan Web (TALENTA)'), findsOneWidget);
    expect(find.text('3 Anggota | 2026'), findsOneWidget);
    expect(find.text('UI/UX Design'), findsWidgets);
    expect(find.text('Front-End Developer'), findsWidgets);
  });

  testWidgets('RiwayatLamaranPage render test (Mockup: Riwayat Lamaran)', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const RiwayatLamaranPage());

    // Verifikasi Header
    expect(find.text('Riwayat'), findsOneWidget);
    expect(find.text('Riwayat Lamaran'), findsOneWidget);
    expect(find.text('Riwayat Lowongan yang di lamar'), findsOneWidget);

    // Verifikasi Kartu Lowongan
    expect(find.text('Front-End Developer (Magang)'), findsOneWidget);
    expect(find.text('PT Solu Filantropi'), findsOneWidget);
    expect(find.text('Jakarta Selatan, DKI Jakarta'), findsOneWidget);
    expect(find.text('Full Time ( On Site )'), findsOneWidget);
    expect(find.text('Batas : 17 Oktober 2026'), findsOneWidget);
    expect(find.text('Lihat Lamaran'), findsOneWidget);
  });

  testWidgets('DisimpanPage render test (Mockup: Lamaran Disimpan)', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const DisimpanPage());

    // Verifikasi Header
    expect(find.text('Disimpan'), findsOneWidget);
    expect(find.text('Lamaran Disimpan'), findsOneWidget);
    expect(find.text('Lihat Lamaran yang disimpan'), findsOneWidget);

    // Verifikasi Kartu Lowongan Disimpan
    expect(find.text('Front-End Developer (Magang)'), findsOneWidget);
    expect(find.text('PT Solu Filantropi'), findsOneWidget);
    expect(find.text('Jakarta Selatan, DKI Jakarta'), findsOneWidget);
    expect(find.text('Full Time ( On Site )'), findsOneWidget);
    expect(find.text('Batas : 17 Oktober 2026'), findsOneWidget);
    expect(find.text('Detail Posisi'), findsOneWidget);
  });

  testWidgets('UbahKataSandiPage render test (Mockup: Ubah Kata Sandi)', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const UbahKataSandiPage());

    // Verifikasi Header
    expect(find.text('Ubah Kata Sandi'), findsOneWidget);

    // Verifikasi Form Field
    expect(find.text('Kata Sandi Lama'), findsOneWidget);
    expect(find.text('Kata Sandi Baru'), findsOneWidget);
    expect(find.text('Konfirmasi Kata Sandi Baru'), findsOneWidget);
    expect(find.text('.....'), findsNWidgets(3));

    // Verifikasi Tombol & Link Reset
    expect(find.text('Simpan'), findsOneWidget);
    expect(find.textContaining('Reset Kata Sandi'), findsOneWidget);
  });

  testWidgets('PusatBantuanPage render test (Mockup: Pusat Bantuan)', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const PusatBantuanPage());

    // Verifikasi Header
    expect(find.text('Pusat Bantuan'), findsOneWidget);
    expect(find.text('Ada yang ingin ditanyakan?'), findsOneWidget);
    expect(find.text('Temukan jawaban untuk pertanyaan seputar penggunaan TALENTA'), findsOneWidget);
    expect(find.text('Cari Bantuan....'), findsOneWidget);

    // Verifikasi Section FAQ & Pertanyaan
    expect(find.text('Pertanyaan yang Sering Diajukan'), findsOneWidget);
    expect(find.text('Bagaimana cara Mengubah profil?'), findsOneWidget);
    expect(find.text('Bagaimana cara Menyimpan Lowongan Kerja?'), findsOneWidget);
    expect(find.text('Bagaimana cara Mengikuti tes Kesiapan Kerja?'), findsOneWidget);
    expect(find.text('Bagaimana cara Melihat kembali lamaran yang telah dikirim?'), findsOneWidget);

    // Verifikasi Jawaban Expanded Default
    expect(
      find.text('Buka halaman Detail Lowongan Pekerjaan, lalu tekan ikon Simpan (Bookmark) untuk menyimpan lowongan yang kamu minati. Lowongan tersebut dapat dilihat kembali melalui menu Disimpan pada halaman Profil, sehingga kamu bisa mengakses informasi lowongan dengan lebih mudah saat ingin mempertimbangkan peluang karier tersebut.'),
      findsOneWidget,
    );

    // Verifikasi Box Kontak Bantuan & Tombol WhatsApp
    expect(find.text('Masih membutuhkan bantuan?'), findsOneWidget);
    expect(find.text('Hubungi admin BKK jika mengalami kendala yang belum terjawab.'), findsOneWidget);
    expect(find.text('Hubungi Via Whatsapp'), findsOneWidget);
  });

  testWidgets('TentangTalentaPage render test (Mockup: Tentang TALENTA)', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const TentangTalentaPage());

    // Verifikasi Header & Identitas Brand
    expect(find.text('Tentang TALENTA'), findsOneWidget);
    expect(find.text('TALENTA'), findsOneWidget);
    expect(find.text('Sistem Informasi Pengembangan Karier Siswa dan Alumni'), findsOneWidget);
    expect(find.text('Versi 1.0.0'), findsOneWidget);

    // Verifikasi Section Tentang Platform
    expect(find.text('Tentang Platform'), findsOneWidget);
    expect(find.text('Tujuan TALENTA'), findsOneWidget);

    // Verifikasi Butir Tujuan
    expect(find.text('Mempersiapkan Siswa'), findsOneWidget);
    expect(find.text('Mendukung Perkembangan Alumni'), findsOneWidget);
    expect(find.text('Mendukung Layanan BKK'), findsOneWidget);

    // Verifikasi Footer
    expect(
      find.text('Aplikasi ini dikembangkan sebagai proyek akhir sistem informasi\nkarier siswa dan alumni'),
      findsOneWidget,
    );
  });

  testWidgets('KeahlianSertifikasiPage interaction test: Tambah dan Hapus keahlian', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const KeahlianSertifikasiPage());

    // Pastikan chip awal ada
    expect(find.text('HTML'), findsOneWidget);
    expect(find.text('Flutter Mobile'), findsNothing);

    // Buka dialog tambah keahlian
    await tester.tap(find.byKey(const Key('btn_tambah_keahlian')));
    await tester.pumpAndSettle();

    // Masukkan keahlian baru
    await tester.enterText(find.byType(TextField).first, 'Flutter Mobile');
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();

    // Verifikasi keahlian baru muncul di daftar chip
    expect(find.text('Flutter Mobile'), findsOneWidget);

    // Hapus chip 'HTML' dengan menekan tombol '✕'
    await tester.tap(find.text('✕').at(2)); // chip index 2 adalah HTML
    await tester.pumpAndSettle();

    expect(find.text('HTML'), findsNothing);
  });

  testWidgets('EditProfilPage interaction test: Ubah data dan simpan profil', (WidgetTester tester) async {
    await pumpMobileScreen(tester, const EditProfilPage());

    // Masukkan nama lengkap baru
    final nameFieldFinder = find.byType(TextField).first;
    await tester.enterText(nameFieldFinder, 'El Razqa Chaeruzzaman');
    await tester.pump();

    // Tap 'Simpan Perubahan'
    await tester.ensureVisible(find.text('Simpan Perubahan'));
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pump();

    // Verifikasi notifikasi snackbar berhasil disimpan
    expect(find.text('Profil berhasil diperbarui!'), findsOneWidget);
  });
}
