import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class CreateTopicScreen extends StatefulWidget {
  const CreateTopicScreen({super.key});

  @override
  State<CreateTopicScreen> createState() => _CreateTopicScreenState();
}

class _CreateTopicScreenState extends State<CreateTopicScreen> {
  final _formKey = GlobalKey<FormState>();
  final _supabaseService = SupabaseService();

  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _authorController = TextEditingController();

  final Color primaryColor = const Color(0xFF1E4620);
  bool _isLoading = false;

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        await _supabaseService.createTopic(
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          authorName: _authorController.text.trim(),
        );
        if (mounted) Navigator.pop(context, true); 
      } catch (e) {
        setState(() => _isLoading = false);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('เกิดข้อผิดพลาด: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.black), onPressed: () => Navigator.pop(context)),
        title: const Text('สร้างกระทู้ใหม่', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              onPressed: _isLoading ? null : _submitForm,
              child: _isLoading 
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                  : const Text('โพสต์เลย', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24.0),
              children: [
                TextFormField(
                  controller: _titleController,
                  maxLength: 100,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  validator: (val) => val == null || val.isEmpty ? 'กรุณาระบุหัวข้อกระทู้' : null,
                  decoration: InputDecoration(
                    hintText: 'ตั้งชื่อหัวข้อที่น่าสนใจ...',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    border: InputBorder.none,
                    counterText: '',
                  ),
                ),
                const Divider(),
                TextFormField(
                  controller: _contentController,
                  maxLines: 10,
                  style: const TextStyle(fontSize: 16, height: 1.6),
                  validator: (val) => val == null || val.isEmpty ? 'กรุณาระบุเนื้อหากระทู้' : null,
                  decoration: InputDecoration(
                    hintText: 'แบ่งปันเรื่องราวหรือความคิดเห็นของคุณที่นี่...',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    border: InputBorder.none,
                  ),
                ),
                const Divider(),
                const SizedBox(height: 16),
                const Text('ตั้งนามแฝง (ไม่ระบุจะเป็นผู้เยี่ยมชมนิรนาม)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _authorController,
                  decoration: InputDecoration(
                    hintText: 'เช่น แมวน้อยนิรนาม, นักศึกษาฝึกงาน',
                    filled: true,
                    fillColor: Colors.grey[100],
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _authorController.dispose();
    super.dispose();
  }
}