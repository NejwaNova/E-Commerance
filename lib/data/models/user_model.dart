/// Represents a user returned by GET /users/:id.
class AppUser {
  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String? phone;
  final String? city;
  final String? street;

  AppUser({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.phone,
    this.city,
    this.street,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as Map<String, dynamic>?;
    final address = json['address'] as Map<String, dynamic>?;
    return AppUser(
      id: json['id'] as int,
      username: json['username'] as String? ?? '',
      email: json['email'] as String? ?? '',
      firstName: name?['firstname'] as String? ?? '',
      lastName: name?['lastname'] as String? ?? '',
      phone: json['phone'] as String?,
      city: address?['city'] as String?,
      street: address?['street'] as String?,
    );
  }
}
