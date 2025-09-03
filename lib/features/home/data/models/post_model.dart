import 'package:intl/intl.dart';
import 'package:zaweyetna_app/features/home/data/models/poll_option_model.dart';

class Post {
  final String id;
  final String userId;
  final String userName;
  final String userAvatarUrl;
  final String content;
  final String? imageUrl;
  int likesCount;
  final int commentsCount;
  final DateTime timestamp;
  final String type;
  final String? subject;

  // Like state
  bool isLikedByCurrentUser;

  // Poll state
  final List<PollOption>? options;
  String? userVotedOptionId;

  Post({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatarUrl,
    required this.content,
    this.imageUrl,
    this.likesCount = 0,
    this.commentsCount = 0,
    required this.timestamp,
    required this.type,
    this.subject,
    this.isLikedByCurrentUser = false,
    this.options,
    this.userVotedOptionId,
  });

  String get timeAgo {
    final Duration diff = DateTime.now().difference(timestamp);
    if (diff.inDays > 30) {
      return DateFormat.yMMMd('ar').format(timestamp);
    }
    if (diff.inDays > 0) return 'منذ ${diff.inDays} يوم';
    if (diff.inHours > 0) return 'منذ ${diff.inHours} ساعة';
    if (diff.inMinutes > 0) return 'منذ ${diff.inMinutes} دقيقة';
    return 'الآن';
  }

  factory Post.fromMap(
    Map<String, dynamic> map, {
    String? currentUserId,
  }) {
    final profile =
        map['profiles'] as Map<String, dynamic>? ?? {};
    final likes = map['post_likes'] as List<dynamic>? ?? [];
    final pollOptionsData =
        map['poll_options'] as List<dynamic>? ?? [];

    String? votedOptionId;
    if (currentUserId != null) {
      for (var optionData in pollOptionsData) {
        final votes =
            optionData['poll_votes'] as List<dynamic>? ?? [];
        if (votes.any(
          (vote) => vote['user_id'] == currentUserId,
        )) {
          votedOptionId = optionData['id'];
          break;
        }
      }
    }

    return Post(
      id: map['id'],
      userId: map['user_id'],
      userName: profile['name'] ?? 'مستخدم غير معروف',
      userAvatarUrl:
          profile['avatar_url'] ??
          'https://placehold.co/100/A0BFE0/FFFFFF?text=Z',
      content: map['content'],
      imageUrl: map['image_url'],
      likesCount: map['likes_count'] ?? 0,
      commentsCount: map['comments_count'] ?? 0,
      timestamp: DateTime.parse(map['created_at']),
      type: map['type'] ?? 'text',
      subject: map['subject'],
      isLikedByCurrentUser:
          currentUserId != null &&
          likes.any((like) => like['user_id'] == currentUserId),
      options:
          pollOptionsData
              .map((opt) => PollOption.fromMap(opt))
              .toList(),
      userVotedOptionId: votedOptionId,
    );
  }
}
