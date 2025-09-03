import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zaweyetna_app/features/profile/data/model/app_user.dart';
import 'package:zaweyetna_app/features/study_files/data/model/study_file.dart';

class StudyFilesViewModel extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  List<StudyFile> _studyFiles = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<StudyFile> get studyFiles => _studyFiles;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchStudyFiles() async {
    _isLoading = true;
    notifyListeners();
    try {
      final List<Map<String, dynamic>> response = await _supabase
          .from('study_files')
          .select('*, profiles(id, name, avatar_url)')
          .order('created_at', ascending: false);
      _studyFiles =
          response.map((map) => StudyFile.fromMap(map)).toList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'فشل جلب الملفات: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

    Future<void> uploadStudyFile({
    required String title,
    String? description,
    required String fileUrl,
    required String fileType,
    String? course,
    String? major,
    required AppUser currentUser,
  }) async {
    if (currentUser.id.isEmpty) {
      _errorMessage =
          "الملف الشخصي غير جاهز، لا يمكن حفظ الملف.";
      notifyListeners();
      return;
    }
    _errorMessage = null;
    try {
      final newFileData = {
        'user_id': currentUser.id,
        'title': title,
        'description': description,
        'file_url': fileUrl,
        'file_type': fileType,
        'course': course,
        'major': major,
      };
      final response = await Supabase.instance.client
          .from('study_files')
          .insert(newFileData)
          .select('*, profiles(id, name, avatar_url)');
      final newFile = StudyFile.fromMap(response.first);
      _studyFiles.insert(0, newFile);
    } on PostgrestException catch (e) {
      _errorMessage = "فشل حفظ بيانات الملف: ${e.message}";
    }
    notifyListeners();
  }

  Future<void> deleteStudyFile(String fileId) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final fileToDelete = _studyFiles.firstWhere(
        (file) => file.id == fileId,
      );

      if (fileToDelete.fileUrl.isNotEmpty) {
        try {
          final uri = Uri.parse(fileToDelete.fileUrl);
          final pathToDelete = uri.pathSegments
              .sublist(
                uri.pathSegments.indexOf('study_files_bucket') +
                    1,
              )
              .join('/');
          await _supabase.storage
              .from('study_files_bucket')
              .remove([pathToDelete]);
        } on StorageException catch (e) {
          debugPrint("Storage Error on delete: ${e.message}");
        }
      }

      await _supabase
          .from('study_files')
          .delete()
          .eq('id', fileId);

      _studyFiles.removeWhere((file) => file.id == fileId);
    } on PostgrestException catch (e) {
      _errorMessage = "فشل حذف الملف: ${e.message}";
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع: $e';
    }
    notifyListeners();
  }
}
