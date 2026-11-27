class ProfileModel {
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String role;
  final String image;
  final String username;


  ProfileModel({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.role,
    required this.image,
    required this.username,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      role: json['role'] ?? '',
      image: json['image'] ?? '',
      username: json['username'] ?? '',
    );
  }

  const ProfileModel.empty()
    : firstName = '',
      lastName = '',
      email = '',
      phone = '',
      role = '',
      image = '',
      username = '';
}