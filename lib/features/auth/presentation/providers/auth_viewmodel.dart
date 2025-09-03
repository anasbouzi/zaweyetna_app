
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zaweyetna_app/features/profile/data/model/app_user.dart';

class AuthViewModel extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;

  /// Constructor initializes the ViewModel.
  /// It immediately checks for an existing session and then listens for future auth state changes.
  AuthViewModel() {
    _initialize();
    _supabase.auth.onAuthStateChange.listen((data) {
      _handleAuthStateChange(data.session);
    });
  }

  /// Checks for an existing session when the app starts.
  void _initialize() {
    _handleAuthStateChange(_supabase.auth.currentSession);
  }

  /// Handles auth state changes from Supabase (sign in, sign out).
  ///
  /// This is the single source of truth for the user's authentication status.
  /// It correctly separates the authentication state from the profile loading state.
  /// A failure to load the profile does NOT log the user out.
  Future<void> _handleAuthStateChange(Session? session) async {
    _isLoading = true;
    notifyListeners();

    if (session?.user != null) {
      _isAuthenticated = true; // The user is definitely authenticated.
      try {
        final response = await _supabase
            .from('profiles')
            .select()
            .eq('id', session!.user.id)
            .single();
        _currentUser = AppUser.fromMap(response);
        _errorMessage = null; // Profile loaded successfully.
      } catch (e) {
        // Profile loading failed, but the user remains authenticated.
        _errorMessage = 'فشل في تحميل بيانات الملف الشخصي.';
        _currentUser = null; // Can't display profile data.
        debugPrint("Error fetching profile: $e");
      }
    } else {
      // User is not logged in.
      _isAuthenticated = false;
      _currentUser = null;
      _errorMessage = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Handles user login with email and password.
  Future<void> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      // The onAuthStateChange listener will handle the successful login state change.
    } on AuthException catch (e) {
      _errorMessage = _handleAuthException(e);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع.';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Handles new user registration.
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String major,
    required String year,
    String? campusLocation,
    File? imageFile,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final AuthResponse res = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
          'major': major,
          'year': year,
          'campus_location': campusLocation,
        },
      );

      // After sign-up, the user needs to confirm their email.
      // We can upload the avatar after they log in for the first time.
      // This makes the sign-up process more robust.
      if (res.user != null && imageFile != null) {
        await updateUserAvatar(imageFile, userId: res.user!.id);
      }

    } on AuthException catch (e) {
      _errorMessage = _handleAuthException(e);
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع أثناء التسجيل: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Updates the user's profile picture.
  Future<void> updateUserAvatar(File imageFile, {String? userId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final id = userId ?? _currentUser?.id;
    if (id == null) {
      _errorMessage = "لم يتم العثور على المستخدم.";
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      final imageExtension = imageFile.path.split('.').last.toLowerCase();
      final imageBytes = await imageFile.readAsBytes();
      final imagePath = '$id/avatar.$imageExtension';

      // Upload image to 'avatars' bucket
      await _supabase.storage.from('avatars').uploadBinary(
        imagePath,
        imageBytes,
        fileOptions: const FileOptions(upsert: true, contentType: 'image/jpeg'),
      );

      // Get public URL
      final imageUrl = _supabase.storage.from('avatars').getPublicUrl(imagePath);

      // Update profile table
      await _supabase.from('profiles').update({'avatar_url': imageUrl}).eq('id', id);

      // Update local user object for immediate UI feedback
      if (_currentUser != null && userId == null) {
        final updatedUserMap = _currentUser!.toMap()..['avatar_url'] = imageUrl;
        _currentUser = AppUser.fromMap(updatedUserMap);
      } else {
        // If it was a new user or something is out of sync, refetch the profile.
        await _handleAuthStateChange(_supabase.auth.currentSession);
      }

    } on StorageException catch (e) {
      _errorMessage = "فشل رفع الصورة: ${e.message}";
    } catch (e) {
      _errorMessage = "حدث خطأ غير متوقع: $e";
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Logs the current user out.
  Future<void> logout() async {
    await _supabase.auth.signOut();
    // The onAuthStateChange listener will handle state updates.
  }

  /// A helper function to translate Supabase auth errors into Arabic.
  String _handleAuthException(AuthException e) {
    if (e.message.toLowerCase().contains('invalid login credentials')) {
      return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
    } else if (e.message.toLowerCase().contains('email not confirmed')) {
      return 'الرجاء تأكيد بريدك الإلكتروني أولاً.';
    } else if (e.message.toLowerCase().contains('user already registered')) {
      return 'هذا البريد الإلكتروني مسجل بالفعل.';
    }
    return 'فشل المصادقة: ${e.message}';
  }
}
