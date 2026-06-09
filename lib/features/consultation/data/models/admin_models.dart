class AdminDashboardModel {
  final int totalUsers;
  final int totalPlants;
  final int totalConsultations;
  final int pendingConsultations;
  final int totalSpecies;
  final int totalExperts;

  AdminDashboardModel({
    required this.totalUsers,
    required this.totalPlants,
    required this.totalConsultations,
    required this.pendingConsultations,
    required this.totalSpecies,
    required this.totalExperts,
  });

  factory AdminDashboardModel.fromJson(Map<String, dynamic> json) {
    return AdminDashboardModel(
      totalUsers: json['totalUsers'] ?? 0,
      totalPlants: json['totalPlants'] ?? 0,
      totalConsultations: json['totalConsultations'] ?? 0,
      pendingConsultations: json['pendingConsultations'] ?? 0,
      totalSpecies: json['totalSpecies'] ?? 0,
      totalExperts: json['totalExperts'] ?? 0,
    );
  }
}

class UserModel {
  final int id;
  final String fullName;
  final String email;
  final String role;
  final bool isActive;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.isActive,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'User',
      isActive: json['isActive'] ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}
