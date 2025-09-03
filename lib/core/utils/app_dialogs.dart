import 'package:flutter/material.dart';

class AppDialogs {
  // دالة لعرض رسالة نجاح
  static Future<void> showSuccessDialog(
    BuildContext context,
    String message,
  ) async {
    return showDialog<void>(
      context: context,
      barrierDismissible:
          false, // لا يمكن إغلاق مربع الحوار بالنقر خارجاً
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ), // حواف دائرية
          title: const Row(
            children: [
              Icon(
                Icons.check_circle,
                color: Colors.green,
              ), // أيقونة النجاح
              SizedBox(width: 10),
              Text('نجاح'),
            ],
          ),
          content: SingleChildScrollView(
            child: ListBody(children: <Widget>[Text(message)]),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('حسناً'),
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop(); // إغلاق مربع الحوار
              },
            ),
          ],
        );
      },
    );
  }

  // دالة لعرض رسالة خطأ
  static Future<void> showErrorDialog(
    BuildContext context,
    String message,
  ) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.error,
                color: Colors.red,
              ), // أيقونة الخطأ
              SizedBox(width: 10),
              Text('خطأ'),
            ],
          ),
          content: SingleChildScrollView(
            child: ListBody(children: <Widget>[Text(message)]),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('حسناً'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // دالة لعرض مؤشر تحميل (يمكن استخدامها كـ overlay)
  static void showLoadingDialog(
    BuildContext context, {
    String message = 'الرجاء الانتظار...',
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 20),
              Text(message),
            ],
          ),
        );
      },
    );
  }

  // دالة لإخفاء مؤشر التحميل
  static void hideLoadingDialog(BuildContext context) {
    Navigator.of(context).pop();
  }
}
