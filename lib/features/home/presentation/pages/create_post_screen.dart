import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:zaweyetna_app/core/utils/app_dialogs.dart';
import 'package:zaweyetna_app/features/auth/presentation/providers/auth_viewmodel.dart';
import 'package:zaweyetna_app/features/home/presentation/providers/home_view_model.dart';

enum PostType { text, poll }

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contentController = TextEditingController();
  PostType _selectedPostType = PostType.text;

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  // Poll specific state
  final List<TextEditingController> _pollOptionControllers = [
    TextEditingController(),
    TextEditingController(),
  ];

  @override
  void dispose() {
    _contentController.dispose();
    for (var controller in _pollOptionControllers) {
      controller.dispose();
    }
    super.dispose();
  }


  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  void _addPollOption() {
    if (_pollOptionControllers.length < 5) {
      setState(() {
        _pollOptionControllers.add(TextEditingController());
      });
    }
  }

  void _removePollOption(int index) {
    if (_pollOptionControllers.length > 2) {
      setState(() {
        _pollOptionControllers.removeAt(index).dispose();
      });
    }
  }

  Future<void> _handleCreatePost() async {
    if (!_formKey.currentState!.validate()) return;

    final homeViewModel = Provider.of<HomeViewModel>(context, listen: false);
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final currentUser = authViewModel.currentUser;

    if (currentUser == null) {
      AppDialogs.showErrorDialog(context, 'يجب تسجيل الدخول أولاً.');
      return;
    }

    List<String>? options;
    if (_selectedPostType == PostType.poll) {
      options = _pollOptionControllers
          .map((c) => c.text.trim())
          .where((text) => text.isNotEmpty)
          .toList();
      if (options.length < 2) {
        AppDialogs.showErrorDialog(context, 'يجب أن يحتوي الاستطلاع على خيارين على الأقل.');
        return;
      }
    }

    AppDialogs.showLoadingDialog(context, message: 'جاري النشر...');

    await homeViewModel.createPost(
      content: _contentController.text.trim(),
      type: _selectedPostType.name, // 'text' or 'poll'
      currentUser: currentUser,
      pollOptions: options,
      imageFile: _imageFile,
    );

    if (mounted) AppDialogs.hideLoadingDialog(context);

    if (homeViewModel.errorMessage == null) {
      if (mounted) {
        AppDialogs.showSuccessDialog(context, 'تم النشر بنجاح!').then((_) {
          Navigator.of(context).pop();
        });
      }
    } else {
      if (mounted) {
        AppDialogs.showErrorDialog(context, homeViewModel.errorMessage!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إنشاء منشور جديد')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            SegmentedButton<PostType>(
              segments: const [
                ButtonSegment(value: PostType.text, label: Text('منشور'), icon: Icon(Icons.article_outlined)),
                ButtonSegment(value: PostType.poll, label: Text('استطلاع'), icon: Icon(Icons.poll_outlined)),
              ],
              selected: {_selectedPostType},
              onSelectionChanged: (newSelection) {
                setState(() {
                  _selectedPostType = newSelection.first;
                });
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _contentController,
              decoration: InputDecoration(
                labelText: _selectedPostType == PostType.poll ? 'سؤال الاستطلاع' : 'محتوى المنشور',
                hintText: 'ماذا تريد أن تشارك اليوم؟',
                alignLabelWithHint: true,
              ),
              maxLines: 5,
              minLines: 3,
              validator: (v) => v!.isEmpty ? 'الرجاء إدخال المحتوى' : null,
            ),
            const SizedBox(height: 16),

            _buildImagePicker(),
            const SizedBox(height: 16),

            if (_selectedPostType == PostType.poll) _buildPollOptions(),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _handleCreatePost,
              child: const Text('نشر'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Column(
      children: [
        if (_imageFile != null)
          Stack(
            alignment: Alignment.topRight,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  _imageFile!,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
              IconButton(
                icon: const CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: Icon(Icons.close, color: Colors.white, size: 20),
                ),
                onPressed: () => setState(() => _imageFile = null),
              ),
            ],
          )
        else
          OutlinedButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('إضافة صورة (اختياري)'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
      ],
    );
  }

  Widget _buildPollOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('خيارات الاستطلاع', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ..._pollOptionControllers.asMap().entries.map((entry) {
          int index = entry.key;
          TextEditingController controller = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: TextFormField(
              controller: controller,
              decoration: InputDecoration(
                labelText: 'خيار ${index + 1}',
                prefixIcon: const Icon(Icons.radio_button_unchecked),
                suffixIcon: _pollOptionControllers.length > 2
                    ? IconButton(
                        icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                        onPressed: () => _removePollOption(index),
                      )
                    : null,
              ),
              validator: (v) => v!.isEmpty && index < 2 ? 'الخيار لا يمكن أن يكون فارغاً' : null,
            ),
          );
        }),
        if (_pollOptionControllers.length < 5)
          TextButton.icon(
            onPressed: _addPollOption,
            icon: const Icon(Icons.add),
            label: const Text('إضافة خيار آخر'),
          ),
      ],
    );
  }
}
