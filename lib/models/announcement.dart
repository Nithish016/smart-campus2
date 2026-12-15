import 'package:cloud_firestore/cloud_firestore.dart';

class Announcement {
  final String id;
  final String title;
  final String message;
  final String tag; // Academic, Exam, Event, General
  final String authorUid;
  final String authorName;
  final DateTime createdAt;

  Announcement({
    required this.id,
    required this.title,
    required this.message,
    required this.tag,
    required this.authorUid,
    required this.authorName,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Announcement.fromMap(Map<String, dynamic> map, String id) {
    return Announcement(
      id: id,
      title: (map['title'] ?? '') as String,
      message: (map['message'] ?? '') as String,
      tag: (map['tag'] ?? 'General') as String,
      authorUid: (map['authorUid'] ?? '') as String,
      authorName: (map['authorName'] ?? 'Faculty') as String,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'message': message,
      'tag': tag,
      'authorUid': authorUid,
      'authorName': authorName,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
