import 'package:cloud_firestore/cloud_firestore.dart';

class StudyMaterial {
  final String id;
  final String title;
  final String description;
  final String subject;
  final String unit; // Unit 1 .. Unit 5, or Previous Paper
  final String fileUrl;
  final String fileName;
  final String fileType; // pdf, ppt, docx, image
  final String? examYear; // For previous papers (e.g., "2024")
  final bool isPreviousPaper;
  final String uploadedByUid;
  final String uploadedByName;
  final DateTime createdAt;

  StudyMaterial({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.unit,
    required this.fileUrl,
    required this.fileName,
    required this.fileType,
    this.examYear,
    required this.isPreviousPaper,
    required this.uploadedByUid,
    required this.uploadedByName,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory StudyMaterial.fromMap(Map<String, dynamic> map, String id) {
    return StudyMaterial(
      id: id,
      title: (map['title'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      subject: (map['subject'] ?? 'DBMS') as String,
      unit: (map['unit'] ?? 'Unit 1') as String,
      fileUrl: (map['fileUrl'] ?? '') as String,
      fileName: (map['fileName'] ?? 'document.pdf') as String,
      fileType: (map['fileType'] ?? 'pdf') as String,
      examYear: map['examYear'] as String?,
      isPreviousPaper: (map['isPreviousPaper'] ?? false) as bool,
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
      'fileUrl': fileUrl,
      'fileName': fileName,
      'fileType': fileType,
      'examYear': examYear,
      'isPreviousPaper': isPreviousPaper,
      'uploadedByUid': uploadedByUid,
      'uploadedByName': uploadedByName,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  bool get isPdf => fileType.toLowerCase() == 'pdf';
}
