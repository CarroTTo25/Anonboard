class CommentModel {
  final String id;
  final String topicId;
  final String commentText;
  final String authorName;
  final DateTime createdAt;
  final int reportCount;

  CommentModel({
    required this.id,
    required this.topicId,
    required this.commentText,
    required this.authorName,
    required this.createdAt,
    required this.reportCount,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'].toString(),
      topicId: json['topic_id'].toString(),
      commentText: json['comment_text'] ?? '',
      authorName: json['author_name'] ?? 'บุคคลนิรนาม',
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      reportCount: json['report_count'] ?? 0,
    );
  }
}