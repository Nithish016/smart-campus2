import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/announcement.dart';
import '../models/campus_event.dart';
import '../models/quiz_question.dart';
import '../models/study_material.dart';
import '../models/video_lecture.dart';
import '../utils/constants.dart';

class FacultyService {
  bool get _isFirebaseReady => Firebase.apps.isNotEmpty;

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  FirebaseStorage get _storage => FirebaseStorage.instance;

  String _contentTypeForExtension(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'ppt':
        return 'application/vnd.ms-powerpoint';
      case 'pptx':
        return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'png':
        return 'image/png';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      default:
        return 'application/octet-stream';
    }
  }

  Future<String> uploadFileToStorage({
    required Uint8List bytes,
    required String folder,
    required String fileName,
    required String extension,
    void Function(double progress)? onProgress,
  }) async {
    if (!_isFirebaseReady) {
      throw StateError(
        'Firebase is not initialized. Check firebase_options.dart configuration.',
      );
    }

    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path = '$folder/${DateTime.now().millisecondsSinceEpoch}_$safeName';
    final ref = _storage.ref().child(path);

    final task = ref.putData(
      bytes,
      SettableMetadata(contentType: _contentTypeForExtension(extension)),
    );

    if (onProgress != null) {
      task.snapshotEvents.listen((snapshot) {
        if (snapshot.totalBytes > 0) {
          onProgress(snapshot.bytesTransferred / snapshot.totalBytes);
        }
      });
    }

    final snapshot = await task;
    return snapshot.ref.getDownloadURL();
  }

  Future<String> addStudyMaterial(StudyMaterial material) async {
    if (!_isFirebaseReady) {
      throw StateError('Firebase is not initialized.');
    }
    final doc = await _firestore
        .collection(AppConstants.materialsCollection)
        .add(material.toMap());
    return doc.id;
  }

  Future<String> addPreviousPaper(StudyMaterial paper) async {
    if (!_isFirebaseReady) {
      throw StateError('Firebase is not initialized.');
    }
    final doc = await _firestore
        .collection(AppConstants.previousPapersCollection)
        .add(paper.toMap());
    return doc.id;
  }

  Future<String> addVideoLecture(VideoLecture video) async {
    if (!_isFirebaseReady) {
      throw StateError('Firebase is not initialized.');
    }
    final doc = await _firestore
        .collection(AppConstants.videosCollection)
        .add(video.toMap());
    return doc.id;
  }

  Future<String> addQuizQuestion(QuizQuestion question) async {
    if (!_isFirebaseReady) {
      throw StateError('Firebase is not initialized.');
    }
    final doc = await _firestore
        .collection(AppConstants.quizzesCollection)
        .add(question.toMap());
    return doc.id;
  }

  Future<String> addCampusEvent(CampusEvent event) async {
    if (!_isFirebaseReady) {
      throw StateError('Firebase is not initialized.');
    }
    final doc = await _firestore
        .collection(AppConstants.eventsCollection)
        .add(event.toMap());
    return doc.id;
  }

  Future<String> addAnnouncement(Announcement announcement) async {
    if (!_isFirebaseReady) {
      throw StateError('Firebase is not initialized.');
    }
    final doc = await _firestore
        .collection(AppConstants.announcementsCollection)
        .add(announcement.toMap());
    return doc.id;
  }

  Future<void> deleteDocument(String collection, String docId) async {
    if (!_isFirebaseReady) return;
    await _firestore.collection(collection).doc(docId).delete();
  }

  Stream<List<StudyMaterial>> streamMaterials() {
    if (!_isFirebaseReady) return Stream.value(const []);
    return _firestore
        .collection(AppConstants.materialsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => StudyMaterial.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<StudyMaterial>> streamPreviousPapers() {
    if (!_isFirebaseReady) return Stream.value(const []);
    return _firestore
        .collection(AppConstants.previousPapersCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => StudyMaterial.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<VideoLecture>> streamVideos() {
    if (!_isFirebaseReady) return Stream.value(const []);
    return _firestore
        .collection(AppConstants.videosCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => VideoLecture.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<QuizQuestion>> streamQuizzes() {
    if (!_isFirebaseReady) return Stream.value(const []);
    return _firestore
        .collection(AppConstants.quizzesCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => QuizQuestion.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<CampusEvent>> streamEvents() {
    if (!_isFirebaseReady) return Stream.value(const []);
    return _firestore
        .collection(AppConstants.eventsCollection)
        .orderBy('eventDate', descending: false)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => CampusEvent.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<Announcement>> streamAnnouncements() {
    if (!_isFirebaseReady) return Stream.value(const []);
    return _firestore
        .collection(AppConstants.announcementsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => Announcement.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }
}
