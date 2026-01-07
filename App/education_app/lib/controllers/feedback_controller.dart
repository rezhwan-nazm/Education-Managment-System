import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/feedback_model.dart';

class FeedbackController extends GetxController {
  final storage = GetStorage('EducationAppStorage');
  static const String storageKey = 'feedbacks';

  // Map studentId -> List<FeedbackModel> (subject feedback stored under same studentId with subjectId set)
  final feedbacks = <String, List<FeedbackModel>>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadFeedbacks();
  }

  void loadFeedbacks() {
    try {
      final raw = storage.read(storageKey);
      if (raw != null && raw is Map) {
        feedbacks.clear();
        raw.forEach((key, value) {
          final list = <FeedbackModel>[];
          if (value is List) {
            for (final item in value) {
              if (item is Map) {
                list.add(
                  FeedbackModel.fromJson(Map<String, dynamic>.from(item)),
                );
              }
            }
          }
          feedbacks[key] = list;
        });
      }
    } catch (e) {
      // ignore and keep empty
    }
  }

  void saveFeedbacks() {
    try {
      final data = <String, dynamic>{};
      feedbacks.forEach((key, list) {
        data[key] = list.map((f) => f.toJson()).toList();
      });
      storage.write(storageKey, data);
    } catch (e) {
      // ignore
    }
  }

  List<FeedbackModel> getFeedbacksForStudent(String studentId) {
    return feedbacks[studentId] ?? [];
  }

  List<FeedbackModel> getFeedbacksForSubject(
    String studentId,
    String subjectId,
  ) {
    final list = feedbacks[studentId] ?? [];
    return list.where((f) => f.subjectId == subjectId).toList();
  }

  void addFeedback(
    String studentId,
    int rating,
    String? comments, {
    String? subjectId,
  }) {
    final entry = FeedbackModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      studentId: studentId,
      subjectId: subjectId,
      date: DateTime.now(),
      rating: rating,
      comments: comments,
    );

    final list = feedbacks[studentId] ?? [];
    list.insert(0, entry);
    feedbacks[studentId] = list;
    saveFeedbacks();
  }

  void deleteFeedback(String studentId, String id) {
    final list = feedbacks[studentId];
    if (list != null) {
      list.removeWhere((f) => f.id == id);
      feedbacks[studentId] = list;
      saveFeedbacks();
    }
  }
}
