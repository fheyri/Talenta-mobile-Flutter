class AppUser {
  final int id;
  final String name;
  final String email;
  final String role;
  final bool isProfileComplete;
  final int tokenBalance;
  final String? sekolah;
  final String? jurusan;
  final String? kelas;
  final String? nis;
  final String? noHp;
  final String? bio;
  final int? angkatan;
  final String? statusKarier;
  final String? alamat;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.isProfileComplete,
    required this.tokenBalance,
    this.sekolah,
    this.jurusan,
    this.kelas,
    this.nis,
    this.noHp,
    this.bio,
    this.angkatan,
    this.statusKarier,
    this.alamat,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final profileRaw = json['profile'];
    final profile = profileRaw is Map
        ? Map<String, dynamic>.from(profileRaw)
        : const <String, dynamic>{};

    return AppUser(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
      isProfileComplete: json['is_profile_complete'] == true,
      tokenBalance: (json['token_balance'] as num?)?.toInt() ?? 0,
      sekolah: profile['sekolah']?.toString(),
      jurusan: profile['jurusan']?.toString(),
      kelas: profile['kelas']?.toString(),
      nis: profile['nis']?.toString(),
      noHp: profile['no_hp']?.toString(),
      bio: profile['bio']?.toString(),
      angkatan: (profile['angkatan'] as num?)?.toInt(),
      statusKarier: profile['status_karier']?.toString(),
      alamat: profile['alamat']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'is_profile_complete': isProfileComplete,
        'token_balance': tokenBalance,
        'profile': {
          'sekolah': sekolah,
          'jurusan': jurusan,
          'kelas': kelas,
          'nis': nis,
          'no_hp': noHp,
          'bio': bio,
          'angkatan': angkatan,
          'status_karier': statusKarier,
          'alamat': alamat,
        },
      };

  AppUser copyWith({
    int? id,
    String? name,
    String? email,
    String? role,
    bool? isProfileComplete,
    int? tokenBalance,
    String? sekolah,
    String? jurusan,
    String? kelas,
    String? nis,
    String? noHp,
    String? bio,
    int? angkatan,
    String? statusKarier,
    String? alamat,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      tokenBalance: tokenBalance ?? this.tokenBalance,
      sekolah: sekolah ?? this.sekolah,
      jurusan: jurusan ?? this.jurusan,
      kelas: kelas ?? this.kelas,
      nis: nis ?? this.nis,
      noHp: noHp ?? this.noHp,
      bio: bio ?? this.bio,
      angkatan: angkatan ?? this.angkatan,
      statusKarier: statusKarier ?? this.statusKarier,
      alamat: alamat ?? this.alamat,
    );
  }
}
