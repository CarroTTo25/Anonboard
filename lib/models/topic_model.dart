class TopicModel {
  final String id;
  final String title;
  final String content;
  final String authorName;
  final DateTime createdAt;

  TopicModel({
    required this.id,
    required this.title,
    required this.content,
    required this.authorName,
    required this.createdAt,
  });

  // แปลงข้อมูลจาก Supabase (Map) ให้กลายเป็น Object ใน Flutter
  factory TopicModel.fromJson(Map<String, dynamic> json) {
    return TopicModel(
      id: json['id'].toString(),
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      authorName: json['author_name'] ?? 'ผู้เยี่ยมชมนิรนาม',
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  // แปลงข้อมูลกลับเป็น Map เพื่อใช้อัปเดตหรือส่งค่าไปฐานข้อมูล
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      'author_name': authorName,
    };
  }
}