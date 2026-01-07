class FeedbackModel {
  final String id;
  final String studentId;
  final String? subjectId;
  final DateTime date;
  final int rating; // 1-5
  final String? comments;

  FeedbackModel({
    required this.id,
    required this.studentId,
    this.subjectId,
    required this.date,
    required this.rating,
    this.comments,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'subjectId': subjectId,
      'date': date.toIso8601String(),
      'rating': rating,
      'comments': comments,
    };
  }

  factory FeedbackModel.fromJson(Map<String, dynamic> json) {
    return FeedbackModel(
      id: json['id'] ?? '',
      studentId: json['studentId'] ?? '',
      subjectId: json['subjectId'],
      date: json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
      rating: json['rating'] ?? 0,
      comments: json['comments'],
    );
  }
}
