import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zaweyetna_app/core/utils/app_dialogs.dart';
import 'package:zaweyetna_app/features/marketplace/presentation/providers/marketplace_view_model.dart';
import 'package:zaweyetna_app/features/auth/presentation/providers/auth_viewmodel.dart';

class AddAdScreen extends StatefulWidget {
  const AddAdScreen({super.key});

  @override
  State<AddAdScreen> createState() => _AddAdScreenState();
}

class _AddAdScreenState extends State<AddAdScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController =
      TextEditingController();
  final TextEditingController _descriptionController =
      TextEditingController();
  final TextEditingController _priceController =
      TextEditingController();
  final TextEditingController _locationController =
      TextEditingController();

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  String? _selectedCategory;

  final List<String> _categories = [
    'كتب',
    'أجهزة إلكترونية',
    'ملخصات ومذكرات',
    'أدوات مكتبية',
    'ملابس',
    'أخرى',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _addAd() async {
    if (_formKey.currentState!.validate() &&
        _selectedCategory != null) {
      final marketplaceViewModel =
          Provider.of<MarketplaceViewModel>(
            context,
            listen: false,
          );
      final authViewModel = Provider.of<AuthViewModel>(
        context,
        listen: false,
      );
      final supabase = Supabase.instance.client;

      if (authViewModel.currentUser == null) {
        AppDialogs.showErrorDialog(
          context,
          'الرجاء تسجيل الدخول لإضافة إعلان.',
        );
        return;
      }

      AppDialogs.showLoadingDialog(
        context,
        message: 'جاري إضافة الإعلان...',
      );

      String? imageUrl;
      try {
        if (_imageFile != null) {
          final imageBytes = await _imageFile!.readAsBytes();
          final imageExtension =
              _imageFile!.path.split('.').last.toLowerCase();

          final path =
              '${authViewModel.currentUser!.id}/${DateTime.now().millisecondsSinceEpoch}.$imageExtension';

          await supabase.storage
              .from('ads_images')
              .uploadBinary(
                path,
                imageBytes,
                fileOptions: FileOptions(
                  contentType: 'image/$imageExtension',
                  upsert: false,
                ),
              );
          imageUrl = supabase.storage
              .from('ads_images')
              .getPublicUrl(path);
        }

        await marketplaceViewModel.addAd(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          price: double.parse(_priceController.text),
          imageUrl: imageUrl,
          category: _selectedCategory!,
          location:
              _locationController.text.trim().isNotEmpty
                  ? _locationController.text.trim()
                  : null,
          currentUser: authViewModel.currentUser!,
        );

        if (mounted) AppDialogs.hideLoadingDialog(context);

        if (marketplaceViewModel.errorMessage == null) {
          if (mounted) {
            AppDialogs.showSuccessDialog(
              context,
              'تم إضافة الإعلان بنجاح!',
            ).then((_) {
              Navigator.of(context).pop();
            });
          }
        } else {
          if (mounted) {
            AppDialogs.showErrorDialog(
              context,
              marketplaceViewModel.errorMessage!,
            );
          }
        }
      } catch (e) {
        if (mounted) AppDialogs.hideLoadingDialog(context);
        if (mounted) {
          AppDialogs.showErrorDialog(
            context,
            'فشل إضافة الإعلان: $e',
          );
        }
      }
    } else if (_selectedCategory == null) {
      AppDialogs.showErrorDialog(
        context,
        'الرجاء اختيار تصنيف للإعلان.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إضافة إعلان جديد')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'عنوان الإعلان',
                ),
                validator:
                    (value) =>
                        value == null || value.isEmpty
                            ? 'الرجاء إدخال عنوان الإعلان'
                            : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'وصف الإعلان',
                ),
                validator:
                    (value) =>
                        value == null || value.isEmpty
                            ? 'الرجاء إدخال وصف للإعلان'
                            : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                keyboardType:
                    const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                decoration: const InputDecoration(
                  labelText: 'السعر',
                  prefixText: '\$ ',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال السعر';
                  }
                  if (double.tryParse(value) == null) {
                    return 'الرجاء إدخال سعر صحيح';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'التصنيف',
                ),
                items:
                    _categories.map((String category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                onChanged:
                    (String? newValue) => setState(
                      () => _selectedCategory = newValue,
                    ),
                validator:
                    (value) =>
                        value == null
                            ? 'الرجاء اختيار تصنيف'
                            : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'موقع التسليم (اختياري)',
                ),
              ),
              const SizedBox(height: 20),
              if (_imageFile != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    _imageFile!,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.image),
                label: Text(
                  _imageFile == null
                      ? 'اختر صورة للسلعة'
                      : 'تغيير الصورة',
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _addAd,
                child: const Text('إضافة الإعلان'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
