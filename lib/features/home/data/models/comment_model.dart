import 'package:intl/intl.dart';

class Comment {
  final String id;
  final String postId;
  final String userId;
  final String userName;
  final String userAvatarUrl;
  final String content;
  final DateTime timestamp;

  Comment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.userName,
    required this.userAvatarUrl,
    required this.content,
    required this.timestamp,
  });

  String get timeAgo {
    final Duration diff = DateTime.now().difference(timestamp);
    if (diff.inDays > 30) {
      return DateFormat.yMMMd().format(timestamp);
    }
    if (diff.inDays > 0) return '${diff.inDays} يوم مضت';
    if (diff.inHours > 0) return '${diff.inHours} ساعة مضت';
    if (diff.inMinutes > 0) return '${diff.inMinutes} دقيقة مضت';
    return 'الآن';
  }

  factory Comment.fromMap(Map<String, dynamic> map) {
    final profileData = map['profile'] as Map<String, dynamic>?;

    return Comment(
      id: map['id'] as String,
      postId: map['post_id'] as String,
      userId: map['user_id'] as String,
      userName:
          profileData?['name'] as String? ?? 'مستخدم غير معروف',
      userAvatarUrl:
          profileData?['avatar_url'] as String? ??
          'https://placehold.co/100x100/CCCCCC/000000?text=User',
      content: map['content'] as String,
      timestamp: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'post_id': postId,
      'user_id': userId,
      'content': content,
    };
  }
}

