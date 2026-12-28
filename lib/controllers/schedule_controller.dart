
import 'package:get/get.dart';
import '../models/schedule_model.dart';
import '../repositories/schedule_repository.dart';

class ScheduleController extends GetxController {
  final ScheduleRepository _repository =
  ScheduleRepository();

  // Observable variables
  var schedules = <ScheduleModel>[].obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  // Listen to real-time schedules
  @override
  void onInit() {
    super.onInit();
    fetchSchedules();
  }

  // 1. Fetch Schedules
  void fetchSchedules() {
    isLoading.value = true;

    _repository.getSchedules().listen(
          (data) {
        schedules.value = data;
        isLoading.value = false;
        errorMessage.value = '';
      },
      onError: (error) {
        isLoading.value = false;
        errorMessage.value = error.toString();
      },
    );
  }

  // 2. Add Schedule
  Future<void> addSchedule(
      ScheduleModel schedule,
      ) async {
    try {
      await _repository.addSchedule(schedule);
      Get.snackbar('Success', 'Schedule added successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to add schedule');
    }
  }

  // 3. Update Schedule
  Future<void> updateSchedule(
      String id,
      ScheduleModel schedule,
      ) async {
    try {
      await _repository.updateSchedule(id, schedule);
      Get.snackbar('Success', 'Schedule updated successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to update schedule');
    }
  }

  // 4. Delete Schedule
  Future<void> deleteSchedule(String id) async {
    try {
      await _repository.deleteSchedule(id);
      Get.snackbar('Success', 'Schedule deleted successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete schedule');
    }
  }
}
