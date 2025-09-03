import 'package:intl/intl.dart'; // لتنسيق الوقت

class GroupPost {
  final String id;
  final String groupId; // ID المجموعة التي ينتمي إليها المنشور
  final String userId;
  final String userName; // سيتم جلبها من جدول profiles
  final String userAvatarUrl; // سيتم جلبها من جدول profiles
  final String content;
  final String? imageUrl;
  final int likesCount;
  final int commentsCount;
  final DateTime timestamp; // مطابق لـ 'created_at' في القاعدة

  GroupPost({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.userName,
    required this.userAvatarUrl,
    required this.content,
    this.imageUrl,
    this.likesCount = 0,
    this.commentsCount = 0,
    required this.timestamp,
  });

  // دالة مساعدة لتحويل الوقت إلى صيغة "منذ كذا وقت"
  String get timeAgo {
    final Duration diff = DateTime.now().difference(timestamp);

    if (diff.inDays > 30) {
      return DateFormat.yMMMd().format(
        timestamp,
      ); // مثلاً: Jun 30, 2025
    } else if (diff.inDays > 0) {
      return '${diff.inDays} يوم مضت';
    } else if (diff.inHours > 0) {
      return '${diff.inHours} ساعة مضت';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes} دقيقة مضت';
    } else {
      return 'الآن';
    }
  }

  // دالة لتحويل Map (من Supabase) إلى كائن GroupPost
  factory GroupPost.fromMap(Map<String, dynamic> map) {
    final profile =
        map['profiles']
            as Map<
              String,
              dynamic
            >?; // افتراض أننا قمنا بعمل JOIN

    return GroupPost(
      id: map['id'] as String,
      groupId: map['group_id'] as String,
      userId: map['user_id'] as String,
      userName:
          profile?['name'] as String? ?? 'مستخدم غير معروف',
      userAvatarUrl:
          profile?['avatar_url'] as String? ??
          'https://placehold.co/100x100/CCCCCC/000000?text=User',
      content: map['content'] as String,
      imageUrl: map['image_url'] as String?,
      likesCount: map['likes_count'] as int? ?? 0,
      commentsCount: map['comments_count'] as int? ?? 0,
      timestamp: DateTime.parse(map['created_at'] as String),
    );
  }

  // دالة لتحويل كائن GroupPost إلى JSON لإرساله إلى Supabase
  Map<String, dynamic> toMap() {
    return {
      'group_id': groupId,
      'user_id': userId,
      'content': content,
      'image_url': imageUrl,
    };
  }
}
