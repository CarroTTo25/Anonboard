import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:url_launcher/url_launcher.dart';

class TopicDetailModal extends StatefulWidget {
  final Map<String, dynamic> topic;
  const TopicDetailModal({super.key, required this.topic});

  @override
  State<TopicDetailModal> createState() => _TopicDetailModalState();
}

class _TopicDetailModalState extends State<TopicDetailModal> {
  final _supabaseService = SupabaseService();
  final _commentController = TextEditingController();
  final Color primaryColor = const Color(0xFF1E4620);
  final Color textColor = const Color(0xFF2D3142);
  
  bool _isSending = false;
  bool _isNameLoading = true; 
  String _assignedAnonymousName = ''; 
  late Stream<List<Map<String, dynamic>>> _commentsStream;

  @override
  void initState() {
    super.initState();
    _generateUniqueName(); 
    _commentsStream = _supabaseService.streamComments(widget.topic['id'].toString());
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _generateUniqueName() async {
    final List<String> colors = [
      'Blue', 'Red', 'Green', 'White', 'Black', 'Orange', 'Purple', 'Yellow', 'Grey',
      'Pink', 'Brown', 'Teal', 'Cyan', 'Magenta', 'Indigo', 'Maroon', 'Navy', 'Gold', 'Silver'
    ];
    final List<String> animals = [
      'Cat', 'Dog', 'Cow', 'Bird', 'Rabbit', 'Bear', 'Lion', 'Panda', 'Fox', 'Penguin',
      'Tiger', 'Elephant', 'Monkey', 'Dolphin', 'Whale', 'Shark', 'Turtle', 'Frog', 
      'Snake', 'Owl', 'Horse', 'Deer', 'Koala', 'Wolf', 'Hamster'
    ];

    try {
      final response = await Supabase.instance.client
          .from('comments')
          .select('author_name')
          .eq('topic_id', widget.topic['id']);
          
      final List<dynamic> data = response;
      final Set<String> usedNames = data.map((e) => e['author_name'].toString()).toSet();

      final random = Random();
      String newName = '';
      int attempts = 0;

      do {
        final color = colors[random.nextInt(colors.length)];
        final animal = animals[random.nextInt(animals.length)];
        newName = '$color $animal';
        attempts++;
      } while (usedNames.contains(newName) && attempts < 100); 

      if (mounted) {
        setState(() {
          _assignedAnonymousName = newName;
          _isNameLoading = false;
        });
      }
    } catch (e) {
      final random = Random();
      if (mounted) {
        setState(() {
          _assignedAnonymousName = '${colors[random.nextInt(colors.length)]} ${animals[random.nextInt(animals.length)]}';
          _isNameLoading = false;
        });
      }
    }
  }

  String _getTimeAgo(String? rawDate) {
    if (rawDate == null) return 'เมื่อสักครู่';
    try {
      final DateTime date = DateTime.parse(rawDate).toLocal();
      final Duration diff = DateTime.now().difference(date);
      if (diff.inSeconds < 60) return 'เมื่อสักครู่';
      if (diff.inMinutes < 60) return '${diff.inMinutes} นาทีที่แล้ว';
      if (diff.inHours < 24) return '${diff.inHours} ชั่วโมงที่แล้ว';
      if (diff.inDays < 7) return '${diff.inDays} วันที่แล้ว';
      return DateFormat('dd MMM yyyy HH:mm').format(date);
    } catch (e) {
      return 'ไม่ทราบเวลา';
    }
  }

  // ฟังก์ชันกลางสำหรับกดเปิดลิงก์ไปยังเว็บเบราว์เซอร์ خارجي
  Future<void> _onOpenLink(LinkableElement link) async {
    final Uri url = Uri.parse(link.url);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      debugPrint('ไม่สามารถเปิดลิงก์นี้ได้: ${link.url}');
    }
  }

  void _sendComment() async {
    if (_commentController.text.trim().isEmpty) return;
    setState(() => _isSending = true);
    try {
      await _supabaseService.addComment(
        topicId: widget.topic['id'].toString(), 
        commentText: _commentController.text.trim(),
        authorName: _assignedAnonymousName,
      );
      _commentController.clear();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('เกิดข้อผิดพลาด: $e')));
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _reportComment(dynamic commentId, int currentReportCount) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.report_problem, color: Colors.redAccent),
            SizedBox(width: 8),
            Text('รายงานความคิดเห็น', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: const Text('คุณต้องการรายงานความคิดเห็นนี้ใช่หรือไม่? หากโดนรายงานครบ 3 ครั้ง ระบบจะซ่อนความคิดเห็นนี้ทันที'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('ยกเลิก', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('รายงาน', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _supabaseService.reportComment(commentId: commentId.toString(), currentReportCount: currentReportCount);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ส่งรายงานความไม่เหมาะสมเรียบร้อยแล้ว')));
      } catch (e) {
        String msg = e.toString();
        if (msg.contains('23505') || msg.contains('already exists')) {
          msg = '❌ คุณเคยรายงานความคิดเห็นนี้ไปแล้ว';
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: Container(
        width: 700,
        height: MediaQuery.of(context).size.height * 0.85,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16.0, right: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, size: 28, color: Colors.grey),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 40.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(backgroundColor: primaryColor.withOpacity(0.1), radius: 24, child: Icon(Icons.person, color: primaryColor)),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.topic['author_name'] ?? 'ผู้เยี่ยมชมนิรนาม', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                            const SizedBox(height: 2),
                            Text(_getTimeAgo(widget.topic['created_at']), style: const TextStyle(color: Colors.grey, fontSize: 13)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(widget.topic['title'] ?? '', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor, height: 1.3)),
                    const SizedBox(height: 12),
                    
                    // 1. เปลี่ยนเนื้อหากระทู้ให้รองรับ Link
                    Linkify(
                      onOpen: _onOpenLink,
                      text: widget.topic['content'] ?? '',
                      style: TextStyle(fontSize: 15, height: 1.6, color: textColor.withOpacity(0.8)),
                      linkStyle: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
                    ),
                    
                    const SizedBox(height: 24),
                    const Divider(color: Color(0xFFE6E6E6), thickness: 1),
                    const SizedBox(height: 14),
                    StreamBuilder<List<Map<String, dynamic>>>(
                      stream: _commentsStream,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator()));
                        final comments = snapshot.data ?? [];
                        
                        // กรองเฉพาะความคิดเห็นที่ยังไม่โดนแบน
                        final visibleComments = comments.where((c) => (c['report_count'] ?? 0) < 3).toList();
                        
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${visibleComments.length} ความคิดเห็น', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                            const SizedBox(height: 20),
                            if (visibleComments.isEmpty)
                              const Padding(padding: EdgeInsets.symmetric(vertical: 30), child: Center(child: Text('ยังไม่มีความคิดเห็น มาร่วมเป็นคนแรกสิ!', style: TextStyle(color: Colors.grey))))
                            else
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: visibleComments.length, // แก้ไข: ใช้ความยาวของชุดข้อมูลที่กรอกแล้ว
                                itemBuilder: (context, index) {
                                  final comment = visibleComments[index]; // แก้ไข: ดึงข้อมูลจากตัวแปรที่กรองแล้วแทน
                                  final int reportCount = comment['report_count'] ?? 0;
                                  
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 24.0),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        CircleAvatar(radius: 20, backgroundColor: Colors.grey[200], child: Icon(Icons.person, color: Colors.grey[600])),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(comment['author_name'] ?? 'anonymous', style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 14)),
                                                  const SizedBox(width: 8),
                                                  Text(_getTimeAgo(comment['created_at']), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Container(
                                                padding: const EdgeInsets.all(12),
                                                decoration: BoxDecoration(color: const Color(0xFFF4F6F8), borderRadius: BorderRadius.circular(12)),
                                                
                                                // 2. เปลี่ยนข้อความในกล่องคอมเมนต์ให้รองรับ Link
                                                child: Linkify(
                                                  onOpen: _onOpenLink,
                                                  text: comment['comment_text'] ?? '',
                                                  style: TextStyle(color: textColor, fontSize: 14, height: 1.4),
                                                  linkStyle: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              InkWell(
                                                onTap: () => _reportComment(comment['id'], reportCount),
                                                child: Padding(
                                                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                                                  child: Text('รายงานปัญหา', style: TextStyle(color: Colors.grey[500], fontSize: 12, fontWeight: FontWeight.bold)),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.only(left: 30, right: 30, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
              decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.2)))),
              child: Row(
                children: [
                  CircleAvatar(radius: 18, backgroundColor: primaryColor.withOpacity(0.1), child: Icon(Icons.person, color: primaryColor, size: 20)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      enabled: !_isNameLoading,
                      decoration: InputDecoration(
                        hintText: _isNameLoading ? 'กำลังเตรียมชื่อให้คุณ...' : 'แสดงความคิดเห็นในชื่อ $_assignedAnonymousName...',
                        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                        filled: true,
                        fillColor: const Color(0xFFF0F2F5),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    icon: _isSending || _isNameLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send),
                    color: primaryColor,
                    onPressed: (_isSending || _isNameLoading) ? null : _sendComment,
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}