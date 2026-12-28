
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/schedule_model.dart';

class ScheduleRepository {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // Collection reference
  CollectionReference get _schedules =>
      _firestore.collection('class_schedules');

  // 1. Add Schedule
  Future<void> addSchedule(ScheduleModel schedule) async {
    await _schedules.add(schedule.toMap());
  }

  // 2. Get Schedules in Real-Time
  Stream<List<ScheduleModel>> getSchedules() {
    return _schedules
        .orderBy('date')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ScheduleModel.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );
      }).toList();
    });
  }

  // 3. Update Schedule
  Future<void> updateSchedule(
      String id,
      ScheduleModel schedule,
      ) async {
    await _schedules.doc(id).update(schedule.toMap());
  }

  // 4. Delete Schedule
  Future<void> deleteSchedule(String id) async {
    await _schedules.doc(id).delete();
  }
}
