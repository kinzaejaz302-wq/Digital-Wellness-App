
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/assignment_model.dart';

class AssignmentRepository {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // Collection reference
  CollectionReference get _assignments =>
      _firestore.collection('assignments');

  // 1. Add Assignment
  Future<void> addAssignment(AssignmentModel assignment) async {
    await _assignments.add(assignment.toMap());
  }

  // 2. Get Assignments in Real-Time
  Stream<List<AssignmentModel>> getAssignments() {
    return _assignments
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return AssignmentModel.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );
      }).toList();
    });
  }

  // 3. Update Assignment
  Future<void> updateAssignment(
      String id,
      AssignmentModel assignment,
      ) async {
    await _assignments.doc(id).update(assignment.toMap());
  }

  // 4. Delete Assignment
  Future<void> deleteAssignment(String id) async {
    await _assignments.doc(id).delete();
  }
}
