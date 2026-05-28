import '../../core/constants/app_roles.dart';

class UserModel {
  const UserModel({
    required this.uid,
    required this.email,
    this.displayName,
    this.fullName,
    this.role = AppRoles.user,
    this.status = AppUserStatus.active,
    this.targetBand,
    this.focusSkill,
    this.studyMinutesPerDay,
    this.onboardingCompleted = false,
    this.createdAt,
    this.updatedAt,
    this.lastActiveAt,
  });

  final String uid;
  final String email;
  final String? displayName;
  final String? fullName;
  final String role;
  final String status;
  final double? targetBand;
  final String? focusSkill;
  final int? studyMinutesPerDay;
  final bool onboardingCompleted;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastActiveAt;

  String get name {
    final preferredName =
        displayName?.trim().isNotEmpty == true
            ? displayName!.trim()
            : fullName?.trim();
    if (preferredName?.isNotEmpty == true) return preferredName!;
    return email;
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String? ?? '',
      email: map['email'] as String? ?? '',
      displayName: map['displayName'] as String?,
      fullName: map['fullName'] as String?,
      role: _normalizedRole(map['role']),
      status: _normalizedStatus(map['status']),
      targetBand: (map['targetBand'] as num?)?.toDouble(),
      focusSkill: map['focusSkill'] as String?,
      studyMinutesPerDay: map['studyMinutesPerDay'] as int?,
      onboardingCompleted: map['onboardingCompleted'] as bool? ?? false,
      createdAt: _dateTimeFrom(map['createdAt']),
      updatedAt: _dateTimeFrom(map['updatedAt']),
      lastActiveAt: _dateTimeFrom(map['lastActiveAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'fullName': fullName,
      'role': role,
      'status': status,
      'targetBand': targetBand,
      'focusSkill': focusSkill,
      'studyMinutesPerDay': studyMinutesPerDay,
      'onboardingCompleted': onboardingCompleted,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'lastActiveAt': lastActiveAt?.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? fullName,
    String? role,
    String? status,
    double? targetBand,
    String? focusSkill,
    int? studyMinutesPerDay,
    bool? onboardingCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastActiveAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      status: status ?? this.status,
      targetBand: targetBand ?? this.targetBand,
      focusSkill: focusSkill ?? this.focusSkill,
      studyMinutesPerDay: studyMinutesPerDay ?? this.studyMinutesPerDay,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }

  static DateTime? _dateTimeFrom(Object? value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);

    try {
      final converted = (value as dynamic).toDate();
      if (converted is DateTime) return converted;
    } catch (_) {
      return null;
    }

    return null;
  }

  static String _normalizedRole(Object? value) {
    final role = value is String ? value.trim().toLowerCase() : null;
    if (role == AppRoles.admin) return AppRoles.admin;
    return AppRoles.user;
  }

  static String _normalizedStatus(Object? value) {
    final status = value is String ? value.trim().toLowerCase() : null;
    if (AppUserStatus.values.contains(status)) return status!;
    return AppUserStatus.active;
  }
}
