import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final _client = Supabase.instance.client;

  // 1. ฟังก์ชันสร้างกระทู้ใหม่
  Future<void> createTopic({
    required String title,
    required String content,
    required String authorName,
  }) async {
    await _client.from('topics').insert({
      'title': title,
      'content': content,
      'author_name': authorName.isEmpty ? 'ผู้เยี่ยมชมนิรนาม' : authorName,
    });
  }

  // 2. ฟังก์ชันดึงคอมเมนต์แบบ Real-time
  Stream<List<Map<String, dynamic>>> streamComments(String topicId) {
    return _client
        .from('comments')
        .stream(primaryKey: ['id']) 
        .eq('topic_id', topicId)
        .order('created_at', ascending: true);
  }

  // 3. ฟังก์ชันส่งคอมเมนต์
  Future<void> addComment({
    required String topicId,
    required String commentText,
    required String authorName,
  }) async {
    await _client.from('comments').insert({
      'topic_id': topicId,
      'comment_text': commentText,
      'author_name': authorName.isEmpty ? 'บุคคลนิรนาม' : authorName,
    });
  }

  // 4. ฟังก์ชันรายงานกระทู้ (ล็อก 1 บัญชี/ครั้ง)
  Future<void> reportTopic({required String topicId, required int currentReportCount}) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw 'ไม่พบข้อมูลบัญชีผู้ใช้ (กรุณาเปิดใช้งาน Auth หรือ Anonymous Sign-in)';

    // บันทึกลงตารางประวัติ หากซ้ำระบบ Supabase จะพ่น Error Unique Constraint ออกมาเอง
    await _client.from('topic_reports').insert({
      'topic_id': topicId,
      'user_id': userId,
    });

    // หากไม่ซ้ำ (ทำงานมาถึงบรรทัดนี้) ให้ไปบวกแต้มที่ตารางหลัก
    await _client.from('topics').update({
      'report_count': currentReportCount + 1
    }).eq('id', topicId);
  }

  // 5. ฟังก์ชันรายงานคอมเมนต์ (ล็อก 1 บัญชี/ครั้ง)
  Future<void> reportComment({required String commentId, required int currentReportCount}) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw 'ไม่พบข้อมูลบัญชีผู้ใช้';

    // บันทึกลงตารางประวัติป้องกันการกดซ้ำ
    await _client.from('comment_reports').insert({
      'comment_id': commentId,
      'user_id': userId,
    });

    // บวกแต้มรีพอร์ตในตารางหลัก
    await _client.from('comments').update({
      'report_count': currentReportCount + 1
    }).eq('id', commentId);
  }
}