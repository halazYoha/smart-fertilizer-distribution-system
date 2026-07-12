import 'dart:convert';

/// Represents the authenticated user returned by the API.
class UserModel {
  final String  id;
  final String  name;
  final String  username;
  final String? email;
  final String? phone;
  final String  role;
  final String? profileImage;
  final String? lastLogin;

  const UserModel({
    required this.id,
    required this.name,
    required this.username,
    this.email,
    this.phone,
    required this.role,
    this.profileImage,
    this.lastLogin,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id:           json['id']           as String,
      name:         json['name']         as String,
      username:     json['username']     as String,
      email:        json['email']        as String?,
      phone:        json['phone']        as String?,
      role:         json['role']         as String,
      profileImage: json['profileImage'] as String?,
      lastLogin:    json['lastLogin']    as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id':           id,
    'name':         name,
    'username':     username,
    'email':        email,
    'phone':        phone,
    'role':         role,
    'profileImage': profileImage,
    'lastLogin':    lastLogin,
  };

  /// Serialize to JSON string for secure storage.
  String toJsonString() => jsonEncode(toJson());

  /// Deserialize from JSON string (secure storage).
  static UserModel fromJsonString(String jsonStr) =>
      UserModel.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>);

  UserModel copyWith({
    String?  id,
    String?  name,
    String?  username,
    String?  email,
    String?  phone,
    String?  role,
    String?  profileImage,
    String?  lastLogin,
  }) {
    return UserModel(
      id:           id           ?? this.id,
      name:         name         ?? this.name,
      username:     username     ?? this.username,
      email:        email        ?? this.email,
      phone:        phone        ?? this.phone,
      role:         role         ?? this.role,
      profileImage: profileImage ?? this.profileImage,
      lastLogin:    lastLogin    ?? this.lastLogin,
    );
  }

  @override
  String toString() => 'UserModel(id: $id, name: $name, role: $role)';
}
