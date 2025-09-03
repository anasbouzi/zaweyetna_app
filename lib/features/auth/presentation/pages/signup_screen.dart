
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:zaweyetna_app/core/utils/app_dialogs.dart';
import 'package:zaweyetna_app/features/auth/presentation/providers/auth_viewmodel.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _majorController = TextEditingController();
  final _yearController = TextEditingController();

  String? _selectedLocation;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  final List<String> _campusLocations = [
    'كلية الهندسة',
    'كلية العلوم',
    'كلية الآداب',
    'كلية الطب',
    'المكتبة المركزية',
    'مبنى الإدارة'
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _majorController.dispose();
    _yearController.dispose();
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

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      AppDialogs.showErrorDialog(context, 'كلمتا المرور غير متطابقتين.');
      return;
    }

    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    AppDialogs.showLoadingDialog(context, message: 'جاري إنشاء الحساب...');

    await authViewModel.signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      name: _nameController.text.trim(),
      major: _majorController.text.trim(),
      year: _yearController.text.trim(),
      campusLocation: _selectedLocation,
      imageFile: _imageFile,
    );

    if (mounted) AppDialogs.hideLoadingDialog(context);

    if (authViewModel.errorMessage == null) {
      if (mounted) {
        AppDialogs.showSuccessDialog(
          context,
          'تم التسجيل بنجاح! الرجاء التحقق من بريدك الإلكتروني لتفعيل الحساب.',
        ).then((_) {
          if (mounted) {
            Navigator.of(context).pushReplacementNamed('/login');
          }
        });
      }
    } else {
      if (mounted) {
        AppDialogs.showErrorDialog(context, authViewModel.errorMessage!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('إنشاء حساب جديد', textAlign: TextAlign.center, style: textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text('انضم إلى مجتمع زاويتنا الآن', textAlign: TextAlign.center, style: textTheme.titleMedium?.copyWith(color: Theme.of(context).colorScheme.secondary)),
                  const SizedBox(height: 32),
                  Center(
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.grey.shade200,
                        backgroundImage: _imageFile != null ? FileImage(_imageFile!) : null,
                        child: _imageFile == null
                            ? Icon(Icons.camera_alt, color: Colors.grey.shade600, size: 40)
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(child: Text('صورة شخصية (اختياري)', style: textTheme.bodySmall)),
                  const SizedBox(height: 24),
                  _buildTextFormField(controller: _nameController, label: 'الاسم الكامل', icon: Icons.person_outline, validator: (v) => v!.isEmpty ? 'الرجاء إدخال الاسم' : null),
                  const SizedBox(height: 16),
                  _buildTextFormField(controller: _emailController, label: 'البريد الإلكتروني', icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress, validator: (v) => v!.isEmpty || !v.contains('@') ? 'بريد إلكتروني غير صالح' : null),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildTextFormField(controller: _majorController, label: 'التخصص', icon: Icons.school_outlined, validator: (v) => v!.isEmpty ? 'الرجاء إدخال التخصص' : null)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildTextFormField(controller: _yearController, label: 'السنة', icon: Icons.calendar_today_outlined, validator: (v) => v!.isEmpty ? 'الرجاء إدخال السنة' : null)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildDropdown(),
                  const SizedBox(height: 16),
                  _buildTextFormField(controller: _passwordController, label: 'كلمة المرور', icon: Icons.lock_outline, obscureText: true, validator: (v) => v!.length < 8 ? 'كلمة المرور قصيرة جداً' : null),
                  const SizedBox(height: 16),
                  _buildTextFormField(controller: _confirmPasswordController, label: 'تأكيد كلمة المرور', icon: Icons.lock_outline, obscureText: true, validator: (v) => v != _passwordController.text ? 'كلمتا المرور غير متطابقتين' : null),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _handleSignUp,
                    child: const Text('إنشاء الحساب'),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('لديك حساب بالفعل؟', style: textTheme.bodyMedium),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('تسجيل الدخول'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
    );
  }

  Widget _buildDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedLocation,
      decoration: const InputDecoration(
        labelText: 'اختر موقعك في الحرم الجامعي',
        prefixIcon: Icon(Icons.location_on_outlined),
      ),
      items: _campusLocations.map((String location) {
        return DropdownMenuItem<String>(
          value: location,
          child: Text(location),
        );
      }).toList(),
      onChanged: (String? newValue) {
        setState(() {
          _selectedLocation = newValue;
        });
      },
      validator: (value) => value == null ? 'الرجاء اختيار موقع' : null,
    );
  }
}
