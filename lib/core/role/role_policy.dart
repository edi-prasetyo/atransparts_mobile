import '../models/user_role.dart';

/// Kebijakan berbasis peran. Semua perbedaan perilaku antar entitas
/// (harga, metode bayar, benefit) dipusatkan di sini agar UI tetap satu
/// dan tidak tersebar `if (role == ...)` di banyak widget.
class RolePolicy {
  const RolePolicy._();

  /// Tier harga yang berlaku untuk peran tertentu.
  /// - customer: harga general, atau discount bila sedang aktif.
  /// - distributor: harga distributor.
  static String priceTierFor(UserRole role) =>
      role.isDistributor ? 'distributor' : 'general';

  /// Apakah peran ini membayar langsung (true) atau via tempo/efaktur (false).
  static bool paysDirectly(UserRole role) => !role.isDistributor;

  /// Label mode pembayaran untuk ditampilkan di UI.
  static String paymentModeLabel(UserRole role) =>
      role.isDistributor ? 'Tempo / Faktur (Efaktur)' : 'Bayar Langsung';

  /// Apakah peran mendapatkan benefit poin.
  static bool earnsPoint(UserRole role) => true;

  /// Apakah peran mendapatkan harga khusus (distributor).
  static bool hasSpecialPricing(UserRole role) => role.isDistributor;
}