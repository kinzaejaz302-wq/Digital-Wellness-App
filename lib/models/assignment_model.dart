
class AssignmentModel {
  final String id;
  final String title;
  final String description;
  final DateTime deadline;
  final DateTime createdAt;

  AssignmentModel({
    required this.id,
    required this.title,
    required this.description,
    required this.deadline,
    required this.createdAt,
  });

  // Convert Firestore data into AssignmentModel
  factory AssignmentModel.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    return AssignmentModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      deadline: (map['deadline'] as dynamic).toDate(),
      createdAt: (map['createdAt'] as dynamic).toDate(),
    );
  }

  // Convert AssignmentModel into Firestore data
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'deadline': deadline,
      'createdAt': createdAt,
    };
  }
}
