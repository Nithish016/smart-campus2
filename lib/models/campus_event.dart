import 'package:cloud_firestore/cloud_firestore.dart';

class CampusEvent {
  final String id;
  final String title;
  final String description;
  final String category; // Workshop, Hackathon, Seminar, Placement Drive, Tech Fest
  final String venue;
  final DateTime eventDate;
  final String organizer;
  final String? bannerUrl;
  final int maxSeats;
  final int registeredCount;
  final String createdByUid;
  final DateTime createdAt;

  CampusEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.venue,
    required this.eventDate,
    required this.organizer,
    this.bannerUrl,
    this.maxSeats = 200,
    this.registeredCount = 0,
    required this.createdByUid,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isUpcoming => eventDate.isAfter(DateTime.now().subtract(const Duration(hours: 12)));

  factory CampusEvent.fromMap(Map<String, dynamic> map, String id) {
    return CampusEvent(
      id: id,
      title: (map['title'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      category: (map['category'] ?? 'Workshop') as String,
      venue: (map['venue'] ?? 'Main Auditorium') as String,
      eventDate: map['eventDate'] is Timestamp
          ? (map['eventDate'] as Timestamp).toDate()
          : DateTime.now().add(const Duration(days: 3)),
      organizer: (map['organizer'] ?? 'Campus Committee') as String,
      bannerUrl: map['bannerUrl'] as String?,
      maxSeats: (map['maxSeats'] ?? 200) as int,
      registeredCount: (map['registeredCount'] ?? 0) as int,
      createdByUid: (map['createdByUid'] ?? '') as String,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'venue': venue,
      'eventDate': Timestamp.fromDate(eventDate),
      'organizer': organizer,
      'bannerUrl': bannerUrl,
      'maxSeats': maxSeats,
      'registeredCount': registeredCount,
      'createdByUid': createdByUid,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
