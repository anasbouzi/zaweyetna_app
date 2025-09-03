import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zaweyetna_app/features/groups/data/model/group.dart';
import 'package:zaweyetna_app/features/profile/data/model/app_user.dart';

class GroupsViewModel extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  List<Group> _groups = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Group> get groups => _groups;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchGroups() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final response = await _supabase
          .from('groups')
          .select('*, creator:creator_id(id, name, avatar_url)');

      _groups =
          response.map((map) => Group.fromMap(map)).toList();
    } catch (e) {
      _errorMessage = "فشل جلب المجموعات: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createGroup({
    required String name,
    required String description,
    String? imageUrl,
    required AppUser currentUser,
  }) async {
    _errorMessage = null;
    notifyListeners();
    try {
      final newGroupData = {
        'name': name,
        'description': description,
        'creator_id': currentUser.id,
        'creator_name': currentUser.name,
        'image_url': imageUrl,
      };

      final response =
          await _supabase
              .from('groups')
              .insert(newGroupData)
              .select(
                '*, creator:creator_id(id, name, avatar_url)',
              )
              .single();

      final newGroup = Group.fromMap(response);

      await _supabase.from('group_members').insert({
        'group_id': newGroup.id,
        'user_id': currentUser.id,
      });

      _groups.insert(0, newGroup);
    } on PostgrestException catch (e) {
      _errorMessage = "فشل إنشاء المجموعة: ${e.message}";
    } catch (e) {
      _errorMessage = "حدث خطأ غير متوقع: $e";
    }
    notifyListeners();
  }
}
