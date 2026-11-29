import 'dart:async';

import 'package:flutter/widgets.dart';

import '../models/lowongan_model.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/token_storage.dart';

/// Menyediakan daftar lowongan kerja secara real-time untuk Beranda,
/// halaman Lowongan, dan badge/suara notifikasi saat admin menambah lowongan baru.
class JobFeedProvider extends ChangeNotifier with WidgetsBindingObserver {
  JobFeedProvider(this._service, [TokenStorage? storage])
      : _storage = storage ?? TokenStorage() {
    WidgetsBinding.instance.addObserver(this);
    _startPolling();
  }

  final AuthService _service;
  final TokenStorage _storage;

  Timer? _pollTimer;
  bool _isForeground = true;
  bool _isFetching = false;
  bool _hasRemoteData = false;
  bool _seededKnownIds = false;
  String? _authToken;

  final Set<int> _knownJobIds = <int>{};
  int _highestKnownId = 0;

  List<LowonganModel> _jobs = const <LowonganModel>[];
  int _unreadNotificationCount = 0;
  LowonganModel? _latestArrival;
  int _arrivalTick = 0;

  List<LowonganModel> get jobs => _jobs;
  bool get hasRemoteData => _hasRemoteData;
  int get unreadNotificationCount => _unreadNotificationCount;
  LowonganModel? get latestArrival => _latestArrival;
  int get arrivalTick => _arrivalTick;

  void updateAuthToken(String? token) {
    if (_authToken == token) return;
    _authToken = token;
    unawaited(refresh());
  }

  void _startPolling() {
    _pollTimer?.cancel();
    if (!_isForeground) return;
    unawaited(refresh());
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_isForeground) {
        unawaited(refresh());
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = state == AppLifecycleState.resumed;
    if (_isForeground == active) return;
    _isForeground = active;
    if (active) {
      _startPolling();
    } else {
      _pollTimer?.cancel();
      _pollTimer = null;
    }
  }

  Future<void> refresh() async {
    if (_isFetching) return;
    _isFetching = true;
    try {
      final remote = await _service.tryFetchJobs(token: _authToken);
      if (remote == null) return;

      _hasRemoteData = true;

      var shouldCheckNewJobs = true;
      if (!_seededKnownIds) {
        int? savedLastId;
        try {
          savedLastId = await _storage.readLastSeenJobId();
        } catch (_) {}

        if (savedLastId == null) {
          for (final job in remote) {
            _knownJobIds.add(job.id);
            if (job.id > _highestKnownId) _highestKnownId = job.id;
          }
          _seededKnownIds = true;
          shouldCheckNewJobs = false;
          try {
            await _storage.writeLastSeenJobId(_highestKnownId);
          } catch (_) {}
        } else {
          _highestKnownId = savedLastId;
          for (final job in remote) {
            if (job.id <= _highestKnownId) {
              _knownJobIds.add(job.id);
            }
          }
          _seededKnownIds = true;
        }
      }

      if (shouldCheckNewJobs) {
        final newJobs = remote
            .where((job) => !_knownJobIds.contains(job.id) && job.id > _highestKnownId)
            .toList();

        if (newJobs.isNotEmpty) {
          for (final job in newJobs) {
            _knownJobIds.add(job.id);
            if (job.id > _highestKnownId) _highestKnownId = job.id;
          }
          try {
            await _storage.writeLastSeenJobId(_highestKnownId);
          } catch (_) {}
          final newest = newJobs.reduce((a, b) => a.id >= b.id ? a : b);
          _latestArrival = newest;
          _arrivalTick++;
          _unreadNotificationCount += newJobs.length;
          unawaited(NotificationService.showNewJobNotification(newest));
        } else {
          for (final job in remote) {
            _knownJobIds.add(job.id);
            if (job.id > _highestKnownId) _highestKnownId = job.id;
          }
        }
      }

      if (_hasJobListChanged(_jobs, remote)) {
        _jobs = remote;
        notifyListeners();
      } else if (_arrivalTick > 0 && _latestArrival != null && remote.isNotEmpty && remote.first.id == _latestArrival!.id) {
        notifyListeners();
      }
    } finally {
      _isFetching = false;
    }
  }

  bool _hasJobListChanged(List<LowonganModel> prev, List<LowonganModel> next) {
    if (prev.length != next.length) return true;
    for (int i = 0; i < prev.length; i++) {
      if (prev[i].id != next[i].id ||
          prev[i].judul != next[i].judul ||
          prev[i].isBookmarked != next[i].isBookmarked) {
        return true;
      }
    }
    return false;
  }

  void markNotificationsRead() {
    if (_unreadNotificationCount == 0) return;
    _unreadNotificationCount = 0;
    notifyListeners();
  }

  Future<void> toggleBookmark(LowonganModel item) async {
    final idx = _jobs.indexWhere((j) => j.id == item.id);
    if (idx != -1) {
      final updated = List<LowonganModel>.from(_jobs);
      updated[idx] = updated[idx].copyWith(isBookmarked: !updated[idx].isBookmarked);
      _jobs = updated;
      notifyListeners();
    }

    final token = _authToken;
    if (token != null && token.isNotEmpty) {
      await _service.toggleJobBookmark(token: token, jobId: item.id);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pollTimer?.cancel();
    super.dispose();
  }
}

