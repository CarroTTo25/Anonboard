import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'create_topic_screen.dart';
import '../widgets/topic_detail_modal.dart';
import '../services/supabase_service.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _supabaseService = SupabaseService();
  final Color primaryColor = const Color(0xFF1E4620);
  final Color backgroundColor = const Color(0xFFF0F4F8);
  final Color textColor = const Color(0xFF2D3142);

  List<Map<String, dynamic>> _topics = []; 
  bool _isLoading = false; 
  bool _hasMore = true; 
  final int _limit = 5; 
  final ScrollController _scrollController = ScrollController(); 

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _initializeApp();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    await _signInAnonymouslyIfNeeded();
    _fetchTopics(isRefresh: true);
  }

  Future<void> _signInAnonymouslyIfNeeded() async {
    try {
      final session = Supabase.instance.client.auth.currentSession;
      if (session == null) {
        await Supabase.instance.client.auth.signInAnonymously();
        debugPrint('Logged in Anonymously Successfully');
      }
    } catch (e) {
      debugPrint(' Anonymous Sign-in Error: $e');
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _fetchTopics();
    }
  }

  Future<void> _fetchTopics({bool isRefresh = false}) async {
    if (_isLoading || (!_hasMore && !isRefresh)) return;

    setState(() {
      _isLoading = true;
      if (isRefresh) {
        _topics.clear();
        _hasMore = true;
      }
    });

    try {
      final from = _topics.length;
      final to = from + _limit - 1;

      final response = await Supabase.instance.client
          .from('topics')
          .select('*, comments(count)')
          .lt('report_count', 3)
          .lt('comments.report_count', 3) // 🔥 เพิ่มบรรทัดนี้เข้าไปครับ!
          .order('created_at', ascending: false)
          .range(from, to);

      final List<Map<String, dynamic>> newTopics = List<Map<String, dynamic>>.from(response);

      setState(() {
        if (newTopics.length < _limit) {
          _hasMore = false; 
        }
        _topics.addAll(newTopics); 
      });
    } catch (e) {
      debugPrint('Error fetching topics: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('เกิดข้อผิดพลาด: $e')));
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // ฟังก์ชันสำหรับเปิดลิงก์เมื่อมีการคลิก
  Future<void> _onOpenLink(LinkableElement link) async {
    final Uri url = Uri.parse(link.url);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      debugPrint('ไม่สามารถเปิดลิงก์นี้ได้: ${link.url}');
    }
  }

  void _handleReportTopic(dynamic topicId, int currentReportCount) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.report_problem, color: Colors.redAccent),
            SizedBox(width: 8),
            Text('รายงานกระทู้ไม่เหมาะสม', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: const Text('คุณต้องการรายงานกระทู้นี้ใช่หรือไม่? หากโดนรายงานครบ 3 ครั้ง ระบบจะซ่อนกระทู้นี้ออกจากหน้าฟีดทันที'),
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
        await _supabaseService.reportTopic(topicId: topicId.toString(), currentReportCount: currentReportCount);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ส่งรายงานความไม่เหมาะสมเรียบร้อยแล้ว')));
          _fetchTopics(isRefresh: true); 
        }
      } catch (e) {
        String msg = e.toString();
        if (msg.contains('23505') || msg.contains('already exists')) {
          msg = ' คุณเคยรายงานกระทู้นี้ไปแล้ว ไม่สามารถรายงานซ้ำได้';
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: Text('AnonBoard', style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 22)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(backgroundColor: primaryColor.withOpacity(0.1), child: Icon(Icons.person, color: primaryColor)),
          )
        ],
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          child: RefreshIndicator(
            onRefresh: () async => _fetchTopics(isRefresh: true),
            child: _topics.isEmpty && _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _topics.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                          const Center(
                            child: Text(
                              'ยังไม่มีกระทู้ในขณะนี้\nร่วมเป็นคนแรกที่ตั้งกระทู้สิ!',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        controller: _scrollController, 
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
                        itemCount: _topics.length + (_hasMore ? 1 : 0), 
                        itemBuilder: (context, index) {
                          if (index == _topics.length) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20.0),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }

                          final topic = _topics[index];
                          return _buildTopicCard(topic);
                        },
                      ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("สร้างกระทู้", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateTopicScreen()),
          ).then((isPosted) {
            if (isPosted == true) _fetchTopics(isRefresh: true);
          });
        },
      ),
    );
  }

  Widget _buildTopicCard(Map<String, dynamic> topic) {
    final String rawDate = topic['created_at'] ?? DateTime.now().toIso8601String();
    
    // แก้ไขตรงนี้: เพิ่ม .toLocal() เพื่อแปลงเวลาให้ตรงกับ Timezone ของเครื่อง (ไทย)
    final DateTime createdAt = DateTime.parse(rawDate).toLocal();
    final String formattedTime = DateFormat('dd MMM yyyy HH:mm').format(createdAt);
    
    final int currentReportCount = topic['report_count'] ?? 0;

    int commentCount = 0;
    if (topic['comments'] != null && topic['comments'] is List && topic['comments'].isNotEmpty) {
      commentCount = topic['comments'][0]['count'] ?? 0;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(backgroundColor: primaryColor.withOpacity(0.1), child: Text((topic['author_name'] ?? 'A')[0].toUpperCase(), style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold))),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(topic['author_name'] ?? 'ผู้เยี่ยมชมนิรนาม', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                          Text(formattedTime, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: Icon(Icons.more_horiz, color: Colors.grey[600]),
                      onSelected: (val) {
                        if (val == 'report') _handleReportTopic(topic['id'], currentReportCount);
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'report',
                          child: Row(
                            children: [
                              Icon(Icons.report_outlined, color: Colors.redAccent, size: 20),
                              SizedBox(width: 8),
                              Text('รายงานกระทู้นี้', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        )
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 16),
                Text(topic['title'] ?? '', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                const SizedBox(height: 8),
                
                Linkify(
                  onOpen: _onOpenLink,
                  text: topic['content'] ?? '',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: textColor.withOpacity(0.7), height: 1.5),
                  linkStyle: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
                ),
                
                const SizedBox(height: 16),
                Text(
                  commentCount > 0 ? '$commentCount ความคิดเห็น' : '0 ความคิดเห็น',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
          
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12)),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => TopicDetailModal(topic: topic),
                ).then((_) => _fetchTopics(isRefresh: true)); 
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_bubble_outline, size: 20, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text('แสดงความคิดเห็น', style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}