/// Canonical role name constants matching the backend `roles` table.
abstract class UserRole {
  static const admin              = 'admin';
  static const agriculturalOfficer = 'agricultural_officer';
  static const cashier            = 'cashier';
  static const warehouseOfficer   = 'warehouse_officer';
  static const farmer             = 'farmer';

  /// Returns the dashboard route path for a given role.
  /// Throws [ArgumentError] for unknown roles.
  static String dashboardRoute(String role) {
    switch (role) {
      case admin:
        return '/admin/dashboard';
      case agriculturalOfficer:
        return '/officer/dashboard';
      case cashier:
        return '/cashier/dashboard';
      case warehouseOfficer:
        return '/warehouse/dashboard';
      case farmer:
        return '/farmer/dashboard';
      default:
        throw ArgumentError('Unknown role: $role');
    }
  }

  /// Human-readable label for display.
  static String label(String role) {
    switch (role) {
      case admin:              return 'System Administrator';
      case agriculturalOfficer: return 'Agriculture Officer';
      case cashier:            return 'Cashier';
      case warehouseOfficer:   return 'Warehouse Officer';
      case farmer:             return 'Farmer';
      default:                 return role.replaceAll('_', ' ').toUpperCase();
    }
  }

  /// Returns true if the role belongs to office staff (not a farmer).
  static bool isStaff(String role) => role != farmer;
}
