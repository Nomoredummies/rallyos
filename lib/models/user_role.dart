enum UserRole {
  owner,
  manager,
  coach,
  shopStaff,
}

extension UserRoleExtension on UserRole {
  String get label {
    switch (this) {
      case UserRole.owner:
        return 'Owner';
      case UserRole.manager:
        return 'Manager';
      case UserRole.coach:
        return 'Coach';
      case UserRole.shopStaff:
        return 'Shop Staff';
    }
  }
}
