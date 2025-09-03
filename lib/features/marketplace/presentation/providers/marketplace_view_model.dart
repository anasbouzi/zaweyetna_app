import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zaweyetna_app/features/marketplace/data/model/ad_model.dart';
import 'package:zaweyetna_app/features/profile/data/model/app_user.dart';

class MarketplaceViewModel extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  List<Ad> _ads = [];
  List<Ad> _userAds = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Ad> get ads => _ads;
  List<Ad> get userAds => _userAds;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchAds() async {
    _isLoading = true;
    notifyListeners();
    try {
      final List<Map<String, dynamic>> response = await _supabase
          .from('ads')
          .select('*, profiles(id, name, avatar_url)')
          .order('created_at', ascending: false);
      _ads = response.map((map) => Ad.fromMap(map)).toList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'فشل جلب الإعلانات: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchUserAds(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final List<Map<String, dynamic>> response = await _supabase
          .from('ads')
          .select('*, profiles(id, name, avatar_url)')
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      _userAds = response.map((map) => Ad.fromMap(map)).toList();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'فشل جلب إعلانات المستخدم: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addAd({
    required String title,
    required String description,
    required double price,
    String? imageUrl,
    required String category,
    String? location,
    required AppUser currentUser,
  }) async {
    if (currentUser.id.isEmpty) {
      _errorMessage =
          "الملف الشخصي غير جاهز، لا يمكن إضافة إعلان.";
      notifyListeners();
      return;
    }
    _errorMessage = null;
    try {
      final newAdData = {
        'user_id': currentUser.id,
        'title': title,
        'description': description,
        'price': price,
        'image_url': imageUrl,
        'category': category,
        'location': location,
      };
      final response = await Supabase.instance.client
          .from('ads')
          .insert(newAdData)
          .select('*, profiles(id, name, avatar_url)');
      final newAd = Ad.fromMap(response.first);
      _ads.insert(0, newAd);
    } on PostgrestException catch (e) {
      _errorMessage = "فشل إضافة الإعلان: ${e.message}";
    }
    notifyListeners();
  }

  Future<void> deleteAd(String adId) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final adToDelete = _ads.firstWhere((ad) => ad.id == adId);

      // 1. حذف الصورة من Supabase Storage إذا كانت موجودة
      if (adToDelete.imageUrl != null &&
          adToDelete.imageUrl!.isNotEmpty) {
        try {
          final uri = Uri.parse(adToDelete.imageUrl!);
          final pathToDelete = uri.pathSegments
              .sublist(
                uri.pathSegments.indexOf('ads_images') + 1,
              )
              .join('/');
          await _supabase.storage.from('ads_images').remove([
            pathToDelete,
          ]);
        } on StorageException catch (e) {
          // يمكن تجاهل الخطأ إذا لم يتم العثور على الصورة، لكن من الأفضل تسجيله
          debugPrint("Storage Error on delete: ${e.message}");
        }
      }

      // 2. حذف سجل الإعلان من قاعدة البيانات
      await _supabase.from('ads').delete().eq('id', adId);

      // 3. حذف الإعلان من القائمة المحلية
      _ads.removeWhere((ad) => ad.id == adId);
    } on PostgrestException catch (e) {
      _errorMessage = "فشل حذف الإعلان: ${e.message}";
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع: $e';
    }
    notifyListeners();
  }
}
