
import 'package:get/get.dart';
import '../models/assignment_model.dart';
import '../repositories/assignment_repository.dart';

class AssignmentController extends GetxController {
  final AssignmentRepository _repository =
  AssignmentRepository();

  // Observable variables
  var assignments = <AssignmentModel>[].obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  // Listen to real-time assignments
  @override
  void onInit() {
    super.onInit();
    fetchAssignments();
  }

  // 1. Fetch Assignments
  void fetchAssignments() {
    isLoading.value = true;

    _repository.getAssignments().listen(
          (data) {
        assignments.value = data;
        isLoading.value = false;
        errorMessage.value = '';
      },
      onError: (error) {
        isLoading.value = false;
        errorMessage.value = error.toString();
      },
    );
  }

  // 2. Add Assignment
  Future<void> addAssignment(
      AssignmentModel assignment,
      ) async {
    try {
      await _repository.addAssignment(assignment);
      Get.snackbar('Success', 'Assignment added successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to add assignment');
    }
  }

  // 3. Update Assignment
  Future<void> updateAssignment(
      String id,
      AssignmentModel assignment,
      ) async {
    try {
      await _repository.updateAssignment(id, assignment);
      Get.snackbar('Success', 'Assignment updated successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to update assignment');
    }
  }

  // 4. Delete Assignment
  Future<void> deleteAssignment(String id) async {
    try {
      await _repository.deleteAssignment(id);
      Get.snackbar('Success', 'Assignment deleted successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete assignment');
    }
  }
}
