import 'package:intl/intl.dart';

class Group {
  final String id;
  final String name;
  final String? description;
  final String creatorId;
  final String creatorName;
  final String? imageUrl;
  final int membersCount;
  final DateTime createdAt;
  final int? year;

  Group({
    required this.id,
    required this.name,
    this.description,
    required this.creatorId,
    required this.creatorName,
    this.imageUrl,
    this.membersCount = 1,
    required this.createdAt,
    this.year,
  });

  String get timeAgo {
    final Duration diff = DateTime.now().difference(createdAt);
    if (diff.inDays > 30) {
      return DateFormat.yMMMd().format(createdAt);
    }
    if (diff.inDays > 0) return '${diff.inDays} يوم مضت';
    if (diff.inHours > 0) return '${diff.inHours} ساعة مضت';
    if (diff.inMinutes > 0) return '${diff.inMinutes} دقيقة مضت';
    return 'الآن';
  }

  factory Group.fromMap(Map<String, dynamic> map) {
    // 🌟 FIX: Look for the aliased 'creator' relationship data
    final creatorData = map['creator'] as Map<String, dynamic>?;

    return Group(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      creatorId: map['creator_id'] as String,
      // Use the name from the joined 'creator' data if available
      creatorName:
          creatorData?['name'] as String? ??
          map['creator_name'] as String? ??
          'منشئ غير معروف',
      imageUrl: map['image_url'] as String?,
      membersCount: map['members_count'] as int? ?? 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      year: map['year'] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'creator_id': creatorId,
      'creator_name': creatorName,
      'image_url': imageUrl,
      'members_count': membersCount,
      'year': year,
    };
  }
}
