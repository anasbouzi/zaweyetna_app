import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zaweyetna_app/core/utils/app_dialogs.dart';
import 'package:zaweyetna_app/features/home/data/models/post_model.dart';
import 'package:zaweyetna_app/features/home/presentation/providers/comments_view_model.dart';
import 'package:zaweyetna_app/features/auth/presentation/providers/auth_viewmodel.dart';

class CommentsScreen extends StatefulWidget {
  final Post post; // المنشور الذي سيتم عرض تعليقاته

  const CommentsScreen({super.key, required this.post});

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final TextEditingController _commentController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    // جلب التعليقات للمنشور عند تهيئة الشاشة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CommentsViewModel>(
        context,
        listen: false,
      ).fetchCommentsForPost(widget.post.id);
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  // دالة لمعالجة إضافة تعليق جديد
  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) {
      AppDialogs.showErrorDialog(context, 'الرجاء كتابة تعليق.');
      return;
    }

    final commentsViewModel = Provider.of<CommentsViewModel>(
      context,
      listen: false,
    );
    final authViewModel = Provider.of<AuthViewModel>(
      context,
      listen: false,
    );

    if (authViewModel.currentUser == null) {
      AppDialogs.showErrorDialog(
        context,
        'الرجاء تسجيل الدخول لإضافة تعليق.',
      );
      return;
    }

    AppDialogs.showLoadingDialog(
      context,
      message: 'جاري إضافة التعليق...',
    );

    await commentsViewModel.addComment(
      widget.post.id,
      _commentController.text.trim(),
      authViewModel.currentUser!, // تمرير المستخدم الحالي
    );

    AppDialogs.hideLoadingDialog(context);

    if (commentsViewModel.errorMessage == null) {
      _commentController
          .clear(); // مسح حقل التعليق بعد الإضافة بنجاح
    } else {
      AppDialogs.showErrorDialog(
        context,
        commentsViewModel.errorMessage!,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final commentsViewModel = Provider.of<CommentsViewModel>(
      context,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('التعليقات')),
      body: Column(
        children: [
          Expanded(
            child:
                commentsViewModel.isLoading
                    ? const Center(
                      child: CircularProgressIndicator(),
                    )
                    : commentsViewModel.errorMessage != null
                    ? Center(
                      child: Text(
                        'خطأ: ${commentsViewModel.errorMessage}',
                        style: const TextStyle(
                          color: Colors.red,
                        ),
                      ),
                    )
                    : commentsViewModel.comments.isEmpty
                    ? const Center(
                      child: Text(
                        'لا توجد تعليقات حالياً. كن أول من يعلق!',
                      ),
                    )
                    : ListView.builder(
                      itemCount:
                          commentsViewModel.comments.length,
                      itemBuilder: (context, index) {
                        final comment =
                            commentsViewModel.comments[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              12,
                            ),
                          ),
                          elevation: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundImage: NetworkImage(
                                    comment.userAvatarUrl,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            comment.userName,
                                            style:
                                                const TextStyle(
                                                  fontWeight:
                                                      FontWeight
                                                          .bold,
                                                  fontSize: 14,
                                                ),
                                          ),
                                          const SizedBox(
                                            width: 8,
                                          ),
                                          Text(
                                            comment.timeAgo,
                                            style: TextStyle(
                                              color:
                                                  Colors
                                                      .grey[600],
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        comment.content,
                                        style: const TextStyle(
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
          ),
          // حقل إدخال التعليق الجديد
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    decoration: InputDecoration(
                      hintText: 'اكتب تعليقاً...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          25.0,
                        ),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[200],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                    minLines: 1,
                    maxLines: 5,
                  ),
                ),
                const SizedBox(width: 10),
                FloatingActionButton(
                  onPressed: _addComment,
                  mini: true,
                  backgroundColor:
                      Theme.of(context).colorScheme.primary,
                  foregroundColor:
                      Theme.of(context).colorScheme.onPrimary,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
