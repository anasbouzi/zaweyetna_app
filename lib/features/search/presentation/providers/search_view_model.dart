import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zaweyetna_app/features/groups/data/model/group.dart';
import 'package:zaweyetna_app/features/home/data/models/post_model.dart';
import 'package:zaweyetna_app/features/study_files/data/model/study_file.dart';

class SearchViewModel extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  List<dynamic> _searchResults = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _currentQuery = '';

  List<dynamic> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get currentQuery => _currentQuery;

  Future<void> performSearch(String query) async {
    _currentQuery = query.trim();
    if (_currentQuery.isEmpty) {
      _searchResults = [];
      _errorMessage = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      List<dynamic> results = [];

      // Search posts
      final postsResponse = await _supabase
          .from('posts')
          .select('*, profiles(id, name, avatar_url)')
          .or(
            'content.ilike.%$_currentQuery%,subject.ilike.%$_currentQuery%',
          )
          .limit(10);
      results.addAll(
        postsResponse.map((map) => Post.fromMap(map)).toList(),
      );

      // Search study files
      final filesResponse = await _supabase
          .from('study_files')
          .select('*, profiles(id, name, avatar_url)')
          .or(
            'title.ilike.%$_currentQuery%,description.ilike.%$_currentQuery%,course.ilike.%$_currentQuery%',
          )
          .limit(10);
      results.addAll(
        filesResponse
            .map((map) => StudyFile.fromMap(map))
            .toList(),
      );

      final groupsResponse = await _supabase
          .from('groups')
          .select('*, creator:creator_id(id, name, avatar_url)')
          .or(
            'name.ilike.%$_currentQuery%,description.ilike.%$_currentQuery%',
          )
          .limit(10);
      results.addAll(
        groupsResponse.map((map) => Group.fromMap(map)).toList(),
      );

      _searchResults = results;
    } on PostgrestException catch (e) {
      _errorMessage = 'فشل البحث: ${e.message}';
      _searchResults = [];
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع أثناء البحث: $e';
      _searchResults = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchResults = [];
    _errorMessage = null;
    _currentQuery = '';
    notifyListeners();
  }
}
