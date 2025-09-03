import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zaweyetna_app/core/utils/app_dialogs.dart';
import 'package:zaweyetna_app/features/groups/presentation/providers/groups_view_model.dart';
import 'package:zaweyetna_app/features/auth/presentation/providers/auth_viewmodel.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _createGroup() async {
    if (!_formKey.currentState!.validate()) return;

    final groupsViewModel = Provider.of<GroupsViewModel>(context, listen: false);
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final supabase = Supabase.instance.client;

    if (authViewModel.currentUser == null) {
      AppDialogs.showErrorDialog(context, 'الرجاء تسجيل الدخول أولاً.');
      return;
    }

    AppDialogs.showLoadingDialog(context, message: 'جاري إنشاء المجموعة...');

    String? imageUrl;
    try {
      // **THE FIX**: Actual image upload logic instead of placeholder.
      if (_imageFile != null) {
        final imageBytes = await _imageFile!.readAsBytes();
        final imageExtension = _imageFile!.path.split('.').last.toLowerCase();
        final path = '${authViewModel.currentUser!.id}/${DateTime.now().millisecondsSinceEpoch}.$imageExtension';

        await supabase.storage.from('groups_images').uploadBinary(
              path,
              imageBytes,
              fileOptions: FileOptions(contentType: 'image/$imageExtension'),
            );
        imageUrl = supabase.storage.from('groups_images').getPublicUrl(path);
      }

      await groupsViewModel.createGroup(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        imageUrl: imageUrl,
        currentUser: authViewModel.currentUser!,
      );

      if (mounted) AppDialogs.hideLoadingDialog(context);

      if (groupsViewModel.errorMessage == null) {
        if (mounted) {
          AppDialogs.showSuccessDialog(context, 'تم إنشاء المجموعة بنجاح!').then((_) {
            Navigator.of(context).pop();
          });
        }
      } else {
        if (mounted) AppDialogs.showErrorDialog(context, groupsViewModel.errorMessage!);
      }
    } catch (e) {
      if (mounted) AppDialogs.hideLoadingDialog(context);
      if (mounted) AppDialogs.showErrorDialog(context, 'فشل رفع الصورة: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إنشاء مجموعة جديدة')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'اسم المجموعة'),
                validator: (value) => value == null || value.isEmpty ? 'الرجاء إدخال اسم المجموعة' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'وصف المجموعة (اختياري)'),
              ),
              const SizedBox(height: 20),
              if (_imageFile != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(_imageFile!, height: 200, width: double.infinity, fit: BoxFit.cover),
                ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.image),
                label: Text(_imageFile == null ? 'اختر صورة للمجموعة' : 'تغيير الصورة'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _createGroup,
                child: const Text('إنشاء المجموعة'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
