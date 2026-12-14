/// Peran pengguna dalam aplikasi.
///
/// Perbedaan utama antar peran diselesaikan pada layer data/policy
/// (lihat `RolePolicy`), bukan dengan menduplikasi UI.
enum UserRole {
  customer,
  distributor,
  unknown;

  bool get isDistributor => this == UserRole.distributor;
  bool get isCustomer => this == UserRole.customer;

  static UserRole fromName(String? name) {
    switch (name?.trim().toLowerCase()) {
      case 'customer':
        return UserRole.customer;
      case 'distributor':
        return UserRole.distributor;
      default:
        return UserRole.unknown;
    }
  }

  /// Menentukan peran dari daftar nama role yang dikembalikan backend.
  /// Prioritas: distributor > customer > unknown.
  static UserRole fromNames(Iterable<String?> names) {
    final normalized = names
        .whereType<String>()
        .map((e) => e.trim().toLowerCase())
        .toSet();
    if (normalized.contains('distributor')) return UserRole.distributor;
    if (normalized.contains('customer')) return UserRole.customer;
    return UserRole.unknown;
  }
}