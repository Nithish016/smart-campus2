import 'package:cloud_firestore/cloud_firestore.dart';

class QuizQuestion {
  final String id;
  final String subject;
  final String unit;
  final String question;
  final List<String> options;
  final int correctOptionIndex;
  final String explanation;
  final String createdByUid;
  final String createdByName;
  final DateTime createdAt;

  QuizQuestion({
    required this.id,
    required this.subject,
    required this.unit,
    required this.question,
    required this.options,
    required this.correctOptionIndex,
    this.explanation = '',
    required this.createdByUid,
    required this.createdByName,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory QuizQuestion.fromMap(Map<String, dynamic> map, String id) {
    return QuizQuestion(
      id: id,
      subject: (map['subject'] ?? 'DBMS') as String,
      unit: (map['unit'] ?? 'Unit 1') as String,
      question: (map['question'] ?? '') as String,
      options: List<String>.from(map['options'] ?? const []),
      correctOptionIndex: (map['correctOptionIndex'] ?? 0) as int,
      explanation: (map['explanation'] ?? '') as String,
      createdByUid: (map['createdByUid'] ?? '') as String,
      createdByName: (map['createdByName'] ?? 'Faculty') as String,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'subject': subject,
      'unit': unit,
      'question': question,
      'options': options,
      'correctOptionIndex': correctOptionIndex,
      'explanation': explanation,
      'createdByUid': createdByUid,
      'createdByName': createdByName,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
