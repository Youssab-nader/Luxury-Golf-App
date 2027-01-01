enum AuthRole {
  user('user'),
  employee('employee');

  final String value;
  const AuthRole(this.value);

  static AuthRole? fromString(String? raw) {
    if (raw == 'employee') return AuthRole.employee;
    if (raw == 'user') return AuthRole.user;
    return null;
  }
}

class AuthSession {
  final String? token;
  final AuthRole role;
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? photoUrl;
  final String? empId;
  final List<String> permissionCodes;

  const AuthSession({
    required this.role,
    required this.id,
    required this.name,
    required this.email,
    this.token,
    this.phone,
    this.photoUrl,
    this.empId,
    this.permissionCodes = const [],
  });

  bool get isEmployee => role == AuthRole.employee;
  bool get isUser => role == AuthRole.user;

  Map<String, dynamic> toJson() => {
    'token': token,
    'role': role.value,
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'photoUrl': photoUrl,
    'empId': empId,
    'permissionCodes': permissionCodes,
  };

  factory AuthSession.fromUserJson(
    Map<String, dynamic> json, {
    String? token,
  }) {
    return AuthSession(
      token: token,
      role: AuthRole.user,
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? json['phoneNumber'])?.toString(),
      photoUrl: (json['picture'] ?? json['photoURL'])?.toString(),
    );
  }

  factory AuthSession.fromEmployeeJson(
    Map<String, dynamic> json, {
    String? token,
  }) {
    final permsRaw = json['permissions'] ?? json['permission'];
    final perms = <String>[];
    if (permsRaw is List) {
      for (final p in permsRaw) {
        if (p is Map) {
          final name = p['permissionName'] ?? p['code'] ?? p['_id'];
          if (name != null) perms.add(name.toString());
        } else if (p != null) {
          perms.add(p.toString());
        }
      }
    }

    return AuthSession(
      token: token,
      role: AuthRole.employee,
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      empId: (json['empId'] ?? json['employeeId'])?.toString(),
      name: (json['name'] ?? json['fullname'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? json['phoneNumber'])?.toString(),
      permissionCodes: perms,
    );
  }

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final role = AuthRole.fromString(json['role']?.toString()) ?? AuthRole.user;
    return AuthSession(
      token: json['token']?.toString(),
      role: role,
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString(),
      photoUrl: json['photoUrl']?.toString(),
      empId: json['empId']?.toString(),
      permissionCodes:
          (json['permissionCodes'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }
}
