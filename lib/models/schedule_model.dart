
class ScheduleModel {
  final String id;
  final String courseName;
  final DateTime date;
  final String startTime;
  final String endTime;

  ScheduleModel({
    required this.id,
    required this.courseName,
    required this.date,
    required this.startTime,
    required this.endTime,
  });

  // Convert Firestore data into ScheduleModel
  factory ScheduleModel.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    return ScheduleModel(
      id: id,
      courseName: map['courseName'] ?? '',
      date: (map['date'] as dynamic).toDate(),
      startTime: map['startTime'] ?? '',
      endTime: map['endTime'] ?? '',
    );
  }

  // Convert ScheduleModel into Firestore data
  Map<String, dynamic> toMap() {
    return {
      'courseName': courseName,
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
    };
  }
}
