import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zaweyetna_app/features/home/data/models/post_model.dart';
import 'package:zaweyetna_app/features/profile/data/model/app_user.dart';

class HomeViewModel extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  List<Post> _posts = [];
  List<Post> _userPosts = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Post> get posts => _posts;
  List<Post> get userPosts => _userPosts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get _postSelectQuery =>
      '*, profiles(*), post_likes(*), poll_options(*, poll_votes(user_id))';

  Future<void> fetchPosts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _supabase
          .from('posts')
          .select(_postSelectQuery)
          .order('created_at', ascending: false);

      _posts = response
          .map((map) => Post.fromMap(map, currentUserId: userId))
          .toList();
      _errorMessage = null;
    } on PostgrestException catch (e) {
      _errorMessage = 'فشل جلب المنشورات: ${e.message}';
    } catch (e) {
      _errorMessage = 'فشل جلب المنشورات: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createPost({
    required String content,
    required String type,
    required AppUser currentUser,
    List<String>? pollOptions,
    File? imageFile,
  }) async {
    _errorMessage = null;
    notifyListeners();

    try {
      String? imageUrl;
      // Step 1: Upload image if it exists
      if (imageFile != null) {
        final imageExtension = imageFile.path.split('.').last.toLowerCase();
        final imageBytes = await imageFile.readAsBytes();
        final path = '${currentUser.id}/${DateTime.now().millisecondsSinceEpoch}.$imageExtension';

        await _supabase.storage.from('posts_images').uploadBinary(
              path,
              imageBytes,
              fileOptions: FileOptions(contentType: 'image/$imageExtension'),
            );
        imageUrl = _supabase.storage.from('posts_images').getPublicUrl(path);
      }

      // Step 2: Create the post record
      final postResponse = await _supabase
          .from('posts')
          .insert({
            'user_id': currentUser.id,
            'content': content,
            'type': type,
            'image_url': imageUrl, // Can be null
          })
          .select()
          .single();

      final postId = postResponse['id'];

      // Step 3: If it's a poll, create the options
      if (type == 'poll' && pollOptions != null && pollOptions.isNotEmpty) {
        final optionsToInsert = pollOptions
            .map((opt) => {'post_id': postId, 'option_text': opt})
            .toList();
        await _supabase.from('poll_options').insert(optionsToInsert);
      }

      // Step 4: Refresh the feed to show the new post
      await fetchPosts();

    } on PostgrestException catch(e) {
        _errorMessage = 'فشل إنشاء المنشور: ${e.message}';
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع: $e';
    }
    notifyListeners();
  }


  Future<void> fetchUserPosts(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final currentUserId = _supabase.auth.currentUser?.id;
      final List<Map<String, dynamic>> response = await _supabase
          .from('posts')
          .select(_postSelectQuery)
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      _userPosts = response
          .map((map) => Post.fromMap(map, currentUserId: currentUserId))
          .toList();
      _errorMessage = null;
    } on PostgrestException catch (e) {
      _errorMessage = 'فشل جلب منشورات المستخدم: ${e.message}';
    } catch (e) {
      _errorMessage = 'فشل جلب منشورات المستخدم: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleLike(String postId, bool isCurrentlyLiked) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    final postIndex = _posts.indexWhere((p) => p.id == postId);
    if (postIndex != -1) {
      _posts[postIndex].isLikedByCurrentUser = !isCurrentlyLiked;
      _posts[postIndex].likesCount += isCurrentlyLiked ? -1 : 1;
    }
    final userPostIndex = _userPosts.indexWhere((p) => p.id == postId);
    if (userPostIndex != -1) {
      _userPosts[userPostIndex].isLikedByCurrentUser = !isCurrentlyLiked;
      _userPosts[userPostIndex].likesCount += isCurrentlyLiked ? -1 : 1;
    }
    notifyListeners();

    try {
      if (isCurrentlyLiked) {
        await _supabase.from('post_likes').delete().match({'post_id': postId, 'user_id': userId});
      } else {
        await _supabase.from('post_likes').insert({'post_id': postId, 'user_id': userId});
      }
    } catch (e) {
      if (postIndex != -1) {
        _posts[postIndex].isLikedByCurrentUser = isCurrentlyLiked;
        _posts[postIndex].likesCount += isCurrentlyLiked ? 1 : -1;
      }
      if (userPostIndex != -1) {
        _userPosts[userPostIndex].isLikedByCurrentUser = isCurrentlyLiked;
        _userPosts[userPostIndex].likesCount += isCurrentlyLiked ? 1 : -1;
      }
      notifyListeners();
    }
  }

  Future<void> submitVote({required String postId, required String optionId}) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;
    try {
      await _supabase.from('poll_votes').insert({'post_id': postId, 'option_id': optionId, 'user_id': userId});
      final postIndex = _posts.indexWhere((p) => p.id == postId);
      if (postIndex != -1) {
        final post = _posts[postIndex];
        post.userVotedOptionId = optionId;
        final optionIndex = post.options!.indexWhere((o) => o.id == optionId);
        if (optionIndex != -1) {
          post.options![optionIndex].votesCount++;
        }
        notifyListeners();
      }
    } on PostgrestException catch(e) {
      debugPrint("Error submitting vote: ${e.message}");
      await fetchPosts();
    }
  }
}
