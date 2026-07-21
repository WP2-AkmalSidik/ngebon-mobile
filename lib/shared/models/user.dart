class User {
  final int id;
  final String name;
  final String phone;
  final String role;
  final int cutoffDate;

  User({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    required this.cutoffDate,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Pengguna',
      phone: json['phone'] as String? ?? '',
      role: json['role'] as String? ?? 'user',
      cutoffDate: json['cutoff_date'] as int? ?? 1,
    );
  }
}
