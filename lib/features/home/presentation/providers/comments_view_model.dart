import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zaweyetna_app/features/home/data/models/comment_model.dart';
import 'package:zaweyetna_app/features/profile/data/model/app_user.dart';

class CommentsViewModel extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  List<Comment> _comments = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Comment> get comments => _comments;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchCommentsForPost(String postId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final response = await _supabase
          .from('comments')
          .select(
            '*, profile:profiles!user_id(id, name, avatar_url)',
          ) // Explicit Join
          .eq('post_id', postId)
          .order('created_at', ascending: true);

      _comments =
          response.map((map) => Comment.fromMap(map)).toList();
    } catch (e) {
      _errorMessage = "فشل جلب التعليقات: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addComment(
    String postId,
    String content,
    AppUser currentUser,
  ) async {
    _errorMessage = null;
    notifyListeners();
    try {
      final newCommentData = {
        'post_id': postId,
        'user_id': currentUser.id,
        'content': content,
      };

      final response =
          await _supabase
              .from('comments')
              .insert(newCommentData)
              .select(
                '*, profile:profiles!user_id(id, name, avatar_url)',
              )
              .single();

      final newComment = Comment.fromMap(response);
      _comments.add(newComment);
    } on PostgrestException catch (e) {
      _errorMessage = "فشل إضافة التعليق: ${e.message}";
    } catch (e) {
      _errorMessage = "حدث خطأ غير متوقع: $e";
    }
    notifyListeners();
  }
}
