
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/assignment_controller.dart';
import '../models/assignment_model.dart';

class AssignmentsScreen extends StatelessWidget {
  AssignmentsScreen({super.key});

  final AssignmentController controller =
  Get.put(AssignmentController());

  final TextEditingController titleController =
  TextEditingController();

  final TextEditingController descriptionController =
  TextEditingController();

  Future<void> addNewAssignment() async {
    if (titleController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please fill all fields');
      return;
    }

    DateTime deadline =
    DateTime.now().add(const Duration(days: 7));

    AssignmentModel assignment = AssignmentModel(
      id: '',
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      deadline: deadline,
      createdAt: DateTime.now(),
    );

    await controller.addAssignment(assignment);

    titleController.clear();
    descriptionController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assignments'),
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

        if (controller.assignments.isEmpty) {
          return const Center(
            child: Text('No assignments available'),
          );
        }

        return ListView.builder(
          itemCount: controller.assignments.length,
          itemBuilder: (context, index) {
            AssignmentModel assignment =
            controller.assignments[index];

            return Card(
              margin: const EdgeInsets.all(10),
              child: ListTile(
                title: Text(assignment.title),
                subtitle: Text(
                  '${assignment.description}\n'
                      'Deadline: ${assignment.deadline.toString().split(' ')[0]}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(
                    Icons.delete,
                    color: Colors.red,
                  ),
                  onPressed: () {
                    controller.deleteAssignment(
                      assignment.id,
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
              title: const Text('Add Assignment'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Assignment Title',
                    ),
                  ),
                  TextField(
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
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
                    await addNewAssignment();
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
