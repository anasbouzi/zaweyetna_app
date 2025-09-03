import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zaweyetna_app/features/groups/data/model/group_post.dart';
import 'package:zaweyetna_app/features/profile/data/model/app_user.dart';

class GroupFeedViewModel extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  List<GroupPost> _groupPosts = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<GroupPost> get groupPosts => _groupPosts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchGroupPosts(String groupId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final List<Map<String, dynamic>> response = await _supabase
          .from('group_posts')
          .select('*, profiles(id, name, avatar_url)')
          .eq('group_id', groupId)
          .order('created_at', ascending: false);

      _groupPosts =
          response.map((map) => GroupPost.fromMap(map)).toList();
    } on PostgrestException catch (e) {
      _errorMessage = 'فشل جلب منشورات المجموعة: ${e.message}';
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addGroupPost(
    String groupId,
    String content, {
    String? imageUrl,
    required AppUser currentUser, // تم التحديث إلى AppUser
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final Map<String, dynamic> newPostData = {
        'group_id': groupId,
        'user_id': currentUser.id,
        'content': content,
        'image_url': imageUrl,
      };

      final List<Map<String, dynamic>> response = await _supabase
          .from('group_posts')
          .insert(newPostData)
          .select('*, profiles(id, name, avatar_url)');

      if (response.isNotEmpty) {
        final newPost = GroupPost.fromMap(response.first);
        _groupPosts.insert(0, newPost);
        _errorMessage = null;
      } else {
        throw Exception('فشل في إضافة المنشور.');
      }
    } on PostgrestException catch (e) {
      _errorMessage = 'فشل إضافة المنشور: ${e.message}';
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
