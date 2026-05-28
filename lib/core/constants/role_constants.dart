enum UserRole {
  user(1, 'User'),
  expert(2, 'Expert'),
  admin(3, 'Admin');

  final int value;
  final String name;

  const UserRole(this.value, this.name);

  static UserRole fromValue(int value) {
    return UserRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => UserRole.user,
    );
  }

  static UserRole fromString(String name) {
    return UserRole.values.firstWhere(
      (role) => role.name.toLowerCase() == name.toLowerCase(),
      orElse: () => UserRole.user,
    );
  }
}
