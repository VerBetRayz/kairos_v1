class UserSession {
  final String userId;
  final int companyId;
  final int branchId;
  final String role;
  final String? email;

  UserSession({
    required this.userId,
    required this.companyId,
    required this.branchId,
    required this.role,
    this.email,
  });

  factory UserSession.fromJson(Map<String, dynamic> json) {
    return UserSession(
      userId: json['id'] as String,
      companyId: json['tcompany_id'] as int,
      branchId: json['tbranch_id'] as int,
      role: json['role'] as String,
      email: json['email'] as String?,
    );
  }

  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isVendedor => role.toLowerCase() == 'vendedor';
}
