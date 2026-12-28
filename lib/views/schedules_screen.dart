
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/schedule_controller.dart';
import '../models/schedule_model.dart';

class SchedulesScreen extends StatelessWidget {
  SchedulesScreen({super.key});

  final ScheduleController controller =
  Get.put(ScheduleController());

  final TextEditingController courseController =
  TextEditingController();

  final TextEditingController startTimeController =
  TextEditingController();

  final TextEditingController endTimeController =
  TextEditingController();

  DateTime selectedDate = DateTime.now();

  Future<void> addNewSchedule() async {
    if (courseController.text.trim().isEmpty ||
        startTimeController.text.trim().isEmpty ||
        endTimeController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please fill all fields');
      return;
    }

    ScheduleModel schedule = ScheduleModel(
      id: '',
      courseName: courseController.text.trim(),
      date: selectedDate,
      startTime: startTimeController.text.trim(),
      endTime: endTimeController.text.trim(),
    );

    await controller.addSchedule(schedule);

    courseController.clear();
    startTimeController.clear();
    endTimeController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Class Schedules'),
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

        if (controller.schedules.isEmpty) {
          return const Center(
            child: Text('No schedules available'),
          );
        }

        return ListView.builder(
          itemCount: controller.schedules.length,
          itemBuilder: (context, index) {
            ScheduleModel schedule =
            controller.schedules[index];

            return Card(
              margin: const EdgeInsets.all(10),
              child: ListTile(
                leading: const Icon(
                  Icons.calendar_month,
                  color: Colors.deepPurple,
                ),
                title: Text(schedule.courseName),
                subtitle: Text(
                  'Date: ${schedule.date.toString().split(' ')[0]}\n'
                      'Time: ${schedule.startTime} - ${schedule.endTime}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(
                    Icons.delete,
                    color: Colors.red,
                  ),
                  onPressed: () {
                    controller.deleteSchedule(schedule.id);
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
            StatefulBuilder(
              builder: (context, setDialogState) {
                return AlertDialog(
                  title: const Text('Add Class Schedule'),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: courseController,
                          decoration: const InputDecoration(
                            labelText: 'Course Name',
                          ),
                        ),

                        const SizedBox(height: 10),

                        TextButton.icon(
                          onPressed: () async {
                            DateTime? pickedDate =
                            await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime.now(),
                              lastDate: DateTime(2035),
                            );

                            if (pickedDate != null) {
                              setDialogState(() {
                                selectedDate = pickedDate;
                              });
                            }
                          },
                          icon: const Icon(Icons.date_range),
                          label: Text(
                            'Date: ${selectedDate.toString().split(' ')[0]}',
                          ),
                        ),

                        TextField(
                          controller: startTimeController,
                          decoration: const InputDecoration(
                            labelText: 'Start Time',
                            hintText: 'e.g. 09:00 AM',
                          ),
                        ),

                        TextField(
                          controller: endTimeController,
                          decoration: const InputDecoration(
                            labelText: 'End Time',
                            hintText: 'e.g. 10:00 AM',
                          ),
                        ),
                      ],
                    ),
                  ),

                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text('Cancel'),
                    ),

                    ElevatedButton(
                      onPressed: () async {
                        await addNewSchedule();
                        Get.back();
                      },
                      child: const Text('Save'),
                    ),
                  ],
                );
              },
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
