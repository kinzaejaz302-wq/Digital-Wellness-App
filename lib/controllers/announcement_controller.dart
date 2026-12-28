
import 'package:get/get.dart';
import '../models/announcement_model.dart';
import '../repositories/announcement_repository.dart';

class AnnouncementController extends GetxController {
  final AnnouncementRepository _repository =
  AnnouncementRepository();

  // Observable variables
  var announcements = <AnnouncementModel>[].obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  // Listen to real-time announcements
  @override
  void onInit() {
    super.onInit();
    fetchAnnouncements();
  }

  // 1. Fetch Announcements
  void fetchAnnouncements() {
    isLoading.value = true;

    _repository.getAnnouncements().listen(
          (data) {
        announcements.value = data;
        isLoading.value = false;
        errorMessage.value = '';
      },
      onError: (error) {
        isLoading.value = false;
        errorMessage.value = error.toString();
      },
    );
  }

  // 2. Add Announcement
  Future<void> addAnnouncement(
      AnnouncementModel announcement,
      ) async {
    try {
      await _repository.addAnnouncement(announcement);
      Get.snackbar(
        'Success',
        'Announcement added successfully',
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to add announcement');
    }
  }

  // 3. Update Announcement
  Future<void> updateAnnouncement(
      String id,
      AnnouncementModel announcement,
      ) async {
    try {
      await _repository.updateAnnouncement(id, announcement);
      Get.snackbar(
        'Success',
        'Announcement updated successfully',
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to update announcement');
    }
  }

  // 4. Delete Announcement
  Future<void> deleteAnnouncement(String id) async {
    try {
      await _repository.deleteAnnouncement(id);
      Get.snackbar(
        'Success',
        'Announcement deleted successfully',
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete announcement');
    }
  }
}
