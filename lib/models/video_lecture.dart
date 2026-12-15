import 'package:cloud_firestore/cloud_firestore.dart';

class VideoLecture {
  final String id;
  final String title;
  final String description;
  final String subject;
  final String unit;
  final String youtubeUrl;
  final String durationLabel;
  final String uploadedByUid;
  final String uploadedByName;
  final DateTime createdAt;

  VideoLecture({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.unit,
    required this.youtubeUrl,
    this.durationLabel = '20 mins',
    required this.uploadedByUid,
    required this.uploadedByName,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory VideoLecture.fromMap(Map<String, dynamic> map, String id) {
    return VideoLecture(
      id: id,
      title: (map['title'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      subject: (map['subject'] ?? 'DBMS') as String,
      unit: (map['unit'] ?? 'Unit 1') as String,
      youtubeUrl: (map['youtubeUrl'] ?? '') as String,
      durationLabel: (map['durationLabel'] ?? '20 mins') as String,
      uploadedByUid: (map['uploadedByUid'] ?? '') as String,
      uploadedByName: (map['uploadedByName'] ?? 'Faculty') as String,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'subject': subject,
      'unit': unit,
      'youtubeUrl': youtubeUrl,
      'durationLabel': durationLabel,
      'uploadedByUid': uploadedByUid,
      'uploadedByName': uploadedByName,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  String? get youtubeVideoId {
    final uri = Uri.tryParse(youtubeUrl.trim());
    if (uri == null) return null;
    if (uri.host.contains('youtu.be') && uri.pathSegments.isNotEmpty) {
      return uri.pathSegments.first;
    }
    if (uri.queryParameters.containsKey('v')) {
      return uri.queryParameters['v'];
    }
    if (uri.pathSegments.contains('embed') && uri.pathSegments.length >= 2) {
      return uri.pathSegments[1];
    }
    return null;
  }

  String? get thumbnailUrl {
    final vid = youtubeVideoId;
    if (vid == null || vid.isEmpty) return null;
    return 'https://img.youtube.com/vi/$vid/hqdefault.jpg';
  }
}
