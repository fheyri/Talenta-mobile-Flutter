import 'package:flutter_test/flutter_test.dart';

import 'package:talenta_mobile/models/lowongan_model.dart';
import 'package:talenta_mobile/providers/job_feed_provider.dart';
import 'package:talenta_mobile/services/auth_service.dart';
import 'package:talenta_mobile/services/token_storage.dart';

LowonganModel _makeJob(int id, {String title = 'Developer'}) => LowonganModel(
      id: id,
      judul: '$title $id',
      tipe: 'Full-Time',
      durasi: '1 Tahun',
      gaji: 'Rp 5 Jt',
      namaPerusahaan: 'PT Maju Mundur',
      lokasi: 'Cibinong',
      waktuPosting: 'Baru saja',
      batasWaktu: '30 Nov 2026',
    );

class _FakeAuthService extends AuthService {
  List<LowonganModel>? nextJobs;

  _FakeAuthService(this.nextJobs);

  @override
  Future<List<LowonganModel>?> tryFetchJobs({
    String? token,
    String query = '',
    String? search,
    String kategori = '',
    String? category,
  }) async {
    return nextJobs;
  }
}

class _FakeTokenStorage extends TokenStorage {
  int? lastSavedJobId;

  _FakeTokenStorage(this.lastSavedJobId);

  @override
  Future<int?> readLastSeenJobId() async => lastSavedJobId;

  @override
  Future<void> writeLastSeenJobId(int id) async {
    lastSavedJobId = id;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('initial launch seeds highest job ID without notifying old jobs', () async {
    final storage = _FakeTokenStorage(null);
    final service = _FakeAuthService([_makeJob(14), _makeJob(13)]);

    final provider = JobFeedProvider(service, storage);
    addTearDown(provider.dispose);

    await Future<void>.delayed(Duration.zero);
    await provider.refresh();

    expect(storage.lastSavedJobId, 14);
    expect(provider.unreadNotificationCount, 0);
    expect(provider.latestArrival, isNull);
  });

  test('detects new job after restart and on subsequent foreground poll', () async {
    final storage = _FakeTokenStorage(13);
    final service = _FakeAuthService([_makeJob(14, title: 'FE'), _makeJob(13)]);

    final provider = JobFeedProvider(service, storage);
    addTearDown(provider.dispose);

    await Future<void>.delayed(Duration.zero);
    await provider.refresh();

    expect(storage.lastSavedJobId, 14);
    expect(provider.unreadNotificationCount, 1);
    expect(provider.latestArrival?.id, 14);

    service.nextJobs = [_makeJob(15, title: 'BE'), _makeJob(14, title: 'FE'), _makeJob(13)];
    await provider.refresh();

    expect(storage.lastSavedJobId, 15);
    expect(provider.unreadNotificationCount, 2);
    expect(provider.latestArrival?.id, 15);
  });
}
