
class AnnouncementModel {
  final String id;
  final String title;
  final String message;
  final DateTime createdAt;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
  });

  // Convert Firestore data into AnnouncementModel
  factory AnnouncementModel.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    return AnnouncementModel(
      id: id,
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      createdAt: (map['createdAt'] as dynamic).toDate(),
    );
  }

  // Convert AnnouncementModel into Firestore data
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'message': message,
      'createdAt': createdAt,
    };
  }
}
