import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'zaweyetna_app', // اسم التطبيق
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('مرحباً بك في تطبيق ClearShot!'), // عنوان مؤقت
          centerTitle: true,
        ),
        body: const Center(
          child: Text('هنا يبدأ تطبيقك!'), // نص مؤقت
        ),
      ),
    );
  }
}
