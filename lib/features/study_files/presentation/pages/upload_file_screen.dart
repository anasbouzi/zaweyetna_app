import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zaweyetna_app/core/utils/app_dialogs.dart';
import 'package:zaweyetna_app/features/auth/presentation/providers/auth_viewmodel.dart';
import 'package:zaweyetna_app/features/study_files/presentation/providers/study_files_view_model.dart';

class UploadFileScreen extends StatefulWidget {
  const UploadFileScreen({super.key});

  @override
  State<UploadFileScreen> createState() =>
      _UploadFileScreenState();
}

class _UploadFileScreenState extends State<UploadFileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _courseController = TextEditingController();
  final _majorController = TextEditingController();

  PlatformFile? _pickedFile;
  Uint8List? _fileBytes;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _courseController.dispose();
    _majorController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform
          .pickFiles(type: FileType.any);

      if (result != null) {
        setState(() {
          _pickedFile = result.files.first;
          if (kIsWeb) {
            _fileBytes = _pickedFile!.bytes;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        AppDialogs.showErrorDialog(
          context,
          'فشل اختيار الملف: $e',
        );
      }
    }
  }

  Future<void> _uploadFile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_pickedFile == null) {
      AppDialogs.showErrorDialog(
        context,
        'الرجاء اختيار ملف أولاً.',
      );
      return;
    }

    final viewModel = Provider.of<StudyFilesViewModel>(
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
        'يجب تسجيل الدخول لرفع الملفات.',
      );
      return;
    }

    AppDialogs.showLoadingDialog(
      context,
      message: 'جاري رفع الملف...',
    );

    try {
      final fileExtension = _pickedFile!.extension ?? 'bin';
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}.$fileExtension';
      final userId = authViewModel.currentUser!.id;
      final filePath = '$userId/$fileName';

      final fileBytes =
          kIsWeb
              ? _fileBytes!
              : await File(_pickedFile!.path!).readAsBytes();

            await supabase.storage
          .from('study_files_bucket')
          .uploadBinary(filePath, fileBytes);

      final fileUrl = supabase.storage
          .from('study_files_bucket')
          .getPublicUrl(filePath);

      await viewModel.uploadStudyFile(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        course: _courseController.text.trim(),
        major: _majorController.text.trim(),
        fileUrl: fileUrl,
        fileType: fileExtension,
        currentUser: authViewModel.currentUser!,
      );

      if (mounted) AppDialogs.hideLoadingDialog(context);

      if (viewModel.errorMessage == null) {
        if (mounted) {
          AppDialogs.showSuccessDialog(
            context,
            'تم رفع الملف بنجاح!',
          ).then((_) {
            Navigator.of(context).pop();
          });
        }
      } else {
        if (mounted) {
          AppDialogs.showErrorDialog(
            context,
            viewModel.errorMessage!,
          );
        }
      }
    } catch (e) {
      if (mounted) AppDialogs.hideLoadingDialog(context);
      if (mounted) {
        AppDialogs.showErrorDialog(context, 'فشل رفع الملف: $e');
      }
    }
  }

  // (The build method remains the same as provided in the previous turn)
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('رفع ملف دراسي')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('معلومات الملف', style: textTheme.titleLarge),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'عنوان الملف',
                  prefixIcon: Icon(Icons.title),
                ),
                validator:
                    (v) =>
                        v!.isEmpty ? 'الرجاء إدخال عنوان' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'وصف قصير (اختياري)',
                  prefixIcon: Icon(Icons.description_outlined),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _courseController,
                decoration: const InputDecoration(
                  labelText: 'المادة الدراسية (اختياري)',
                  prefixIcon: Icon(Icons.book_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _majorController,
                decoration: const InputDecoration(
                  labelText: 'التخصص (اختياري)',
                  prefixIcon: Icon(Icons.school_outlined),
                ),
              ),
              const SizedBox(height: 24),
              _buildFilePicker(context),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _uploadFile,
                icon: const Icon(Icons.cloud_upload_outlined),
                label: const Text('رفع الملف'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilePicker(BuildContext context) {
    if (_pickedFile != null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(
            context,
          ).colorScheme.primary.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(
              context,
            ).colorScheme.primary.withOpacity(0.2),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _pickedFile!.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.close,
                color: Colors.redAccent,
              ),
              onPressed:
                  () => setState(() {
                    _pickedFile = null;
                    _fileBytes = null;
                  }),
            ),
          ],
        ),
      );
    } else {
      return OutlinedButton.icon(
        onPressed: _pickFile,
        icon: const Icon(Icons.attach_file),
        label: const Text('اختر ملفاً من جهازك'),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          foregroundColor: Theme.of(context).colorScheme.primary,
          side: BorderSide(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      );
    }
  }
}
