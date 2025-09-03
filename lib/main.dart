import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zaweyetna_app/core/theme/app_theme.dart';
import 'package:zaweyetna_app/features/auth/presentation/pages/login_screen.dart';
import 'package:zaweyetna_app/features/auth/presentation/pages/signup_screen.dart';
import 'package:zaweyetna_app/features/auth/presentation/pages/splash_screen.dart';
import 'package:zaweyetna_app/features/auth/presentation/providers/auth_viewmodel.dart';
import 'package:zaweyetna_app/features/groups/presentation/providers/group_feed_view_model.dart';
import 'package:zaweyetna_app/features/groups/presentation/providers/groups_view_model.dart';
import 'package:zaweyetna_app/features/home/presentation/pages/create_post_screen.dart';
import 'package:zaweyetna_app/features/home/presentation/providers/comments_view_model.dart';
import 'package:zaweyetna_app/features/home/presentation/providers/home_view_model.dart';
import 'package:zaweyetna_app/features/marketplace/presentation/pages/add_ad_screen.dart';
import 'package:zaweyetna_app/features/marketplace/presentation/providers/marketplace_view_model.dart';
import 'package:zaweyetna_app/features/search/presentation/providers/search_view_model.dart';
import 'package:zaweyetna_app/features/study_files/presentation/pages/upload_file_screen.dart';
import 'package:zaweyetna_app/features/study_files/presentation/providers/study_files_view_model.dart';
import 'package:zaweyetna_app/main_layout_screen.dart'; //

// --- Supabase Credentials ---
const String supabaseUrl =
    'https://jguxdetevwothgemlrhk.supabase.co';
const String supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpndXhkZXRldndvdGhnZW1scmhrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTE0Njc0ODAsImV4cCI6MjA2NzA0MzQ4MH0.505RZqCF9hfYQE8etRVk_pod8aTl8MCMgJLV95D_BHA';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => HomeViewModel()),
        ChangeNotifierProvider(
          create: (_) => CommentsViewModel(),
        ),
        ChangeNotifierProvider(create: (_) => GroupsViewModel()),
        ChangeNotifierProvider(
          create: (_) => GroupFeedViewModel(),
        ),
        ChangeNotifierProvider(
          create: (_) => StudyFilesViewModel(),
        ),
        ChangeNotifierProvider(create: (_) => SearchViewModel()),
        ChangeNotifierProvider(
          create: (_) => MarketplaceViewModel(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Zaweyetna App",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/home': (context) => const MainLayoutScreen(),
        '/create_post': (context) => const CreatePostScreen(),
        '/upload_file': (context) => const UploadFileScreen(),
        '/add_ad': (context) => const AddAdScreen(),
      },
    );
  }
}
