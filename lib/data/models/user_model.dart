import 'package:dhis2_sdk/domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required String id,
    required String username,
    String? email,
    String? firstName,
    String? lastName,
    required String token,
    required bool isLoggedIn,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super(
    id: id,
    username: username,
    email: email,
    firstName: firstName,
    lastName: lastName,
    token: token,
    isLoggedIn: isLoggedIn,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      email: json['email'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      token: json['token'] ?? '',
      isLoggedIn: json['isLoggedIn'] ?? false,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'token': token,
      'isLoggedIn': isLoggedIn,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory UserModel.fromDatabase(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      username: map['username'],
      email: map['email'],
      firstName: map['firstName'],
      lastName: map['lastName'],
      token: map['token'],
      isLoggedIn: map['isLoggedIn'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  Map<String, dynamic> toDatabase() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'token': token,
      'isLoggedIn': isLoggedIn ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}