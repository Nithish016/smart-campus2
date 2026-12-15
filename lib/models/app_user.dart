import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final String role; // student, faculty, canteen
  final String phone;
  final String? department;
  final String? rollNumber;
  final String? year;
  final String? employeeId;
  final List<String> bookmarkedMaterialIds;
  final List<String> favoriteVideoIds;
  final DateTime createdAt;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.phone,
    this.department,
    this.rollNumber,
    this.year,
    this.employeeId,
    this.bookmarkedMaterialIds = const [],
    this.favoriteVideoIds = const [],
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory AppUser.fromMap(Map<String, dynamic> map, String uid) {
    return AppUser(
      uid: uid,
      name: (map['name'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      role: (map['role'] ?? 'student') as String,
      phone: (map['phone'] ?? '') as String,
      department: map['department'] as String?,
      rollNumber: map['rollNumber'] as String?,
      year: map['year'] as String?,
      employeeId: map['employeeId'] as String?,
      bookmarkedMaterialIds:
          List<String>.from(map['bookmarkedMaterialIds'] ?? const []),
      favoriteVideoIds: List<String>.from(map['favoriteVideoIds'] ?? const []),
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
      'department': department,
      'rollNumber': rollNumber,
      'year': year,
      'employeeId': employeeId,
      'bookmarkedMaterialIds': bookmarkedMaterialIds,
      'favoriteVideoIds': favoriteVideoIds,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  AppUser copyWith({
    String? name,
    String? phone,
    String? department,
    String? rollNumber,
    String? year,
    String? employeeId,
    List<String>? bookmarkedMaterialIds,
    List<String>? favoriteVideoIds,
  }) {
    return AppUser(
      uid: uid,
      name: name ?? this.name,
      email: email,
      role: role,
      phone: phone ?? this.phone,
      department: department ?? this.department,
      rollNumber: rollNumber ?? this.rollNumber,
      year: year ?? this.year,
      employeeId: employeeId ?? this.employeeId,
      bookmarkedMaterialIds:
          bookmarkedMaterialIds ?? this.bookmarkedMaterialIds,
      favoriteVideoIds: favoriteVideoIds ?? this.favoriteVideoIds,
      createdAt: createdAt,
    );
  }
}
