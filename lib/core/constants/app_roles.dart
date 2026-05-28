class AppRoles {
  AppRoles._();

  static const String admin = 'admin';
  static const String user = 'user';

  static const List<String> values = [admin, user];

  static bool isAdmin(String? role) => role == admin;
  static bool isUser(String? role) => role == user;
}

class AppUserStatus {
  AppUserStatus._();

  static const String active = 'active';
  static const String inactive = 'inactive';
  static const String disabled = 'disabled';

  static const List<String> values = [active, inactive, disabled];

  static bool isActive(String? status) => status == active;
}
