import 'package:equatable/equatable.dart';

/// Represents the authenticated user. Kept intentionally small —
/// extend with avatarUrl, phone, etc. as the backend grows.
class UserModel extends Equatable {
  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.token,
  });

  final String id;
  final String email;
  final String fullName;
  final String? token;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['fullName'] as String,
      token: json['token'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'fullName': fullName,
      'token': token,
    };
  }

  @override
  List<Object?> get props => [id, email, fullName, token];
}
