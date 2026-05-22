import 'package:flutter/material.dart';

class CommentBubble extends StatelessWidget {
  final Map<String, dynamic> comment;
  final VoidCallback onReport;

  const CommentBubble({super.key, required this.comment, required this.onReport});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  comment['author_name'] ?? 'บุคคลนิรนาม',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E4620),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(comment['comment_text'] ?? ''),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.report_gmailerrorred, color: Colors.redAccent, size: 20),
            tooltip: 'รายงานความคิดเห็นนี้',
            onPressed: onReport,
          ),
        ],
      ),
    );
  }
}