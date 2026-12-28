

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/announcement_model.dart';

class AnnouncementRepository {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // Collection reference
  CollectionReference get _announcements =>
      _firestore.collection('announcements');

  // 1. Add Announcement
  Future<void> addAnnouncement(
      AnnouncementModel announcement,
      ) async {
    await _announcements.add(announcement.toMap());
  }

  // 2. Get Announcements in Real-Time
  Stream<List<AnnouncementModel>> getAnnouncements() {
    return _announcements
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return AnnouncementModel.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );
      }).toList();
    });
  }

  // 3. Update Announcement
  Future<void> updateAnnouncement(
      String id,
      AnnouncementModel announcement,
      ) async {
    await _announcements.doc(id).update(
      announcement.toMap(),
    );
  }

  // 4. Delete Announcement
  Future<void> deleteAnnouncement(String id) async {
    await _announcements.doc(id).delete();
  }
}
