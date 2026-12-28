
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/announcement_controller.dart';
import '../models/announcement_model.dart';

class AnnouncementsScreen extends StatelessWidget {
  AnnouncementsScreen({super.key});

  final AnnouncementController controller =
  Get.put(AnnouncementController());

  final TextEditingController titleController =
  TextEditingController();

  final TextEditingController messageController =
  TextEditingController();

  Future<void> addNewAnnouncement() async {
    if (titleController.text.trim().isEmpty ||
        messageController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please fill all fields');
      return;
    }

    AnnouncementModel announcement = AnnouncementModel(
      id: '',
      title: titleController.text.trim(),
      message: messageController.text.trim(),
      createdAt: DateTime.now(),
    );

    await controller.addAnnouncement(announcement);

    titleController.clear();
    messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Announcements'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),

      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.errorMessage.isNotEmpty) {
          return Center(
            child: Text(controller.errorMessage.value),
          );
        }

        if (controller.announcements.isEmpty) {
          return const Center(
            child: Text('No announcements available'),
          );
        }

        return ListView.builder(
          itemCount: controller.announcements.length,
          itemBuilder: (context, index) {
            AnnouncementModel announcement =
            controller.announcements[index];

            return Card(
              margin: const EdgeInsets.all(10),
              child: ListTile(
                leading: const Icon(
                  Icons.campaign,
                  color: Colors.deepPurple,
                ),
                title: Text(announcement.title),
                subtitle: Text(
                  '${announcement.message}\n'
                      'Posted: ${announcement.createdAt.toString().split(' ')[0]}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(
                    Icons.delete,
                    color: Colors.red,
                  ),
                  onPressed: () {
                    controller.deleteAnnouncement(
                      announcement.id,
                    );
                  },
                ),
              ),
            );
          },
        );
      }),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        onPressed: () {
          Get.dialog(
            AlertDialog(
              title: const Text('Add Announcement'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Announcement Title',
                    ),
                  ),
                  TextField(
                    controller: messageController,
                    decoration: const InputDecoration(
                      labelText: 'Message',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    await addNewAnnouncement();
                    Get.back();
                  },
                  child: const Text('Save'),
                ),
              ],
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
