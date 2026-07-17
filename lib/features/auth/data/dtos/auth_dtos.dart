/// Auth DTOs — bodies match `postman-collection.json` exactly.
library;

class LoginRequest {
  LoginRequest({required this.email, required this.password});
  final String email;
  final String password;

  Map<String, dynamic> toJson() => {'email': email, 'password': password};
}

/// `register (client minimal)` per postman.
class RegisterClientRequest {
  RegisterClientRequest({
    required this.name,
    required this.email,
    required this.password,
    required this.phoneNumber,
    required this.dateOfBirth,
    required this.country,
    this.isOrganization = false,
    this.organizationName,
    this.organizationAddress,
    this.organizationMail,
  });

  final String name;
  final String email;
  final String password;
  final String phoneNumber;
  final String dateOfBirth; // ISO YYYY-MM-DD
  /// ISO 3166-1 alpha-2 (e.g. `EG`).
  final String country;
  final bool isOrganization;
  final String? organizationName;
  final String? organizationAddress;
  final String? organizationMail;

  Map<String, dynamic> toJson() {
    final m = <String, dynamic>{
      'name': name,
      'email': email,
      'password': password,
      'phoneNumber': phoneNumber,
      'dateOfBirth': dateOfBirth,
      'country': country,
      'type': 'client',
      'isOrganization': isOrganization,
    };
    if (isOrganization) {
      m['organizationName'] = organizationName;
      // Backend field name (see `user.schema` / postman).
      m['organizationaddress'] = organizationAddress;
      m['organizationMail'] = organizationMail;
    }
    return m;
  }
}

class RegisterFreelancerRequest {
  RegisterFreelancerRequest({
    required this.name,
    required this.email,
    required this.password,
    required this.phoneNumber,
    required this.dateOfBirth,
    required this.country,
  });

  final String name;
  final String email;
  final String password;
  final String phoneNumber;
  final String dateOfBirth;
  /// ISO 3166-1 alpha-2 (e.g. `EG`).
  final String country;

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'password': password,
        'phoneNumber': phoneNumber,
        'dateOfBirth': dateOfBirth,
        'country': country,
        'type': 'freelancer',
      };
}

class UpdatePasswordRequest {
  UpdatePasswordRequest({required this.oldPassword, required this.newPassword});
  final String oldPassword;
  final String newPassword;

  Map<String, dynamic> toJson() => {
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      };
}
