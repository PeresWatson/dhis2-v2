import 'dart:convert';
import 'package:dhis2_sdk/domain/entities/dashboard.dart';

class DashboardModel extends Dashboard {
  const DashboardModel({
    required String id,
    required String name,
    String? description,
    required Map<String, dynamic> data,
    DateTime? lastSync,
    required bool isStale,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super(
    id: id,
    name: name,
    description: description,
    data: data,
    lastSync: lastSync,
    isStale: isStale,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      data: json['data'] ?? {},
      lastSync: json['lastSync'] != null ? DateTime.parse(json['lastSync']) : null,
      isStale: json['isStale'] ?? false,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'data': data,
      'lastSync': lastSync?.toIso8601String(),
      'isStale': isStale,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory DashboardModel.fromDatabase(Map<String, dynamic> map) {
    return DashboardModel(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      data: jsonDecode(map['data']),
      lastSync: map['lastSync'] != null ? DateTime.parse(map['lastSync']) : null,
      isStale: map['isStale'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  Map<String, dynamic> toDatabase() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'data': jsonEncode(data),
      'lastSync': lastSync?.toIso8601String(),
      'isStale': isStale ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}