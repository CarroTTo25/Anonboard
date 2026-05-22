import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TopicCard extends StatelessWidget {
  final Map<String, dynamic> topic;
  final VoidCallback onTap;

  const TopicCard({super.key, required this.topic, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final String rawDate = topic['created_at'] ?? DateTime.now().toIso8601String();
    final DateTime createdAt = DateTime.parse(rawDate);
    final String formattedTime = DateFormat('dd MMM yyyy HH:mm').format(createdAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          topic['title'] ?? '',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              topic['content'] ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'ผู้เยี่ยมชมนิรนาม',
                  style: TextStyle(color: Color(0xFF1E4620), fontWeight: FontWeight.bold, fontSize: 12),
                ),
                Text(
                  formattedTime,
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}