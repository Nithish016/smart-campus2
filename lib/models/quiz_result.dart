import 'package:cloud_firestore/cloud_firestore.dart';

class QuizResult {
  final String id;
  final String studentUid;
  final String studentName;
  final String subject;
  final String unit;
  final int score;
  final int totalQuestions;
  final int timeTakenSeconds;
  final DateTime attemptedAt;

  QuizResult({
    required this.id,
    required this.studentUid,
    required this.studentName,
    required this.subject,
    required this.unit,
    required this.score,
    required this.totalQuestions,
    required this.timeTakenSeconds,
    DateTime? attemptedAt,
  }) : attemptedAt = attemptedAt ?? DateTime.now();

  double get percentage =>
      totalQuestions == 0 ? 0 : (score / totalQuestions) * 100;

  factory QuizResult.fromMap(Map<String, dynamic> map, String id) {
    return QuizResult(
      id: id,
      studentUid: (map['studentUid'] ?? '') as String,
      studentName: (map['studentName'] ?? 'Student') as String,
      subject: (map['subject'] ?? 'DBMS') as String,
      unit: (map['unit'] ?? 'All Units') as String,
      score: (map['score'] ?? 0) as int,
      totalQuestions: (map['totalQuestions'] ?? 0) as int,
      timeTakenSeconds: (map['timeTakenSeconds'] ?? 0) as int,
      attemptedAt: map['attemptedAt'] is Timestamp
          ? (map['attemptedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'studentUid': studentUid,
      'studentName': studentName,
      'subject': subject,
      'unit': unit,
      'score': score,
      'totalQuestions': totalQuestions,
      'timeTakenSeconds': timeTakenSeconds,
      'percentage': percentage,
      'attemptedAt': Timestamp.fromDate(attemptedAt),
    };
  }
}
