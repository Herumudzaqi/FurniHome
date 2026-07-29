class UserModel {
  final String id;
  final String name;
  final String email;
  final String? photoBase64;
  final String? phone;
  final String role;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.photoBase64,
    this.phone,
    this.role = 'user',
  });

  factory UserModel.fromMap(Map<String, dynamic> data, String documentId) {
    return UserModel(
      id: documentId,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      photoBase64: data['photoBase64'],
      phone: data['phone'],
      role: data['role'] ?? 'user',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'photoBase64': photoBase64,
      'phone': phone,
      'role': role,
    };
  }
}
