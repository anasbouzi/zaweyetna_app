import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zaweyetna_app/features/groups/data/model/group.dart';
import 'package:zaweyetna_app/features/groups/presentation/providers/group_feed_view_model.dart'; // استيراد GroupFeedViewModel
import 'package:zaweyetna_app/features/auth/presentation/providers/auth_viewmodel.dart'; // استيراد AuthViewModel
import 'package:zaweyetna_app/core/utils/app_dialogs.dart';

class GroupFeedScreen extends StatefulWidget {
  final Group group;

  const GroupFeedScreen({super.key, required this.group});

  @override
  State<GroupFeedScreen> createState() =>
      _GroupFeedScreenState();
}

class _GroupFeedScreenState extends State<GroupFeedScreen> {
  final TextEditingController _postContentController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    // جلب منشورات المجموعة عند تهيئة الشاشة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GroupFeedViewModel>(
        context,
        listen: false,
      ).fetchGroupPosts(widget.group.id);
    });
  }

  @override
  void dispose() {
    _postContentController.dispose();
    super.dispose();
  }

  // دالة لمعالجة إضافة منشور جديد للمجموعة
  Future<void> _addGroupPost() async {
    if (_postContentController.text.trim().isEmpty) {
      AppDialogs.showErrorDialog(
        context,
        'الرجاء كتابة محتوى للمنشور.',
      );
      return;
    }

    final groupFeedViewModel = Provider.of<GroupFeedViewModel>(
      context,
      listen: false,
    );
    final authViewModel = Provider.of<AuthViewModel>(
      context,
      listen: false,
    ); // الحصول على AuthViewModel

    if (authViewModel.currentUser == null) {
      AppDialogs.showErrorDialog(
        context,
        'الرجاء تسجيل الدخول لإنشاء منشور في المجموعة.',
      );
      return;
    }

    AppDialogs.showLoadingDialog(
      context,
      message: 'جاري إضافة المنشور...',
    );

    await groupFeedViewModel.addGroupPost(
      widget.group.id,
      _postContentController.text.trim(),
      // تمرير المستخدم الحالي
      currentUser:
          authViewModel.currentUser!,
    );

    AppDialogs.hideLoadingDialog(context);

    if (groupFeedViewModel.errorMessage == null) {
      _postContentController
          .clear(); // مسح حقل المنشور بعد الإضافة بنجاح
    } else {
      AppDialogs.showErrorDialog(
        context,
        groupFeedViewModel.errorMessage!,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final groupFeedViewModel = Provider.of<GroupFeedViewModel>(
      context,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.group.name,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child:
                groupFeedViewModel.isLoading
                    ? const Center(
                      child: CircularProgressIndicator(),
                    )
                    : groupFeedViewModel.errorMessage != null
                    ? Center(
                      child: Text(
                        'خطأ: ${groupFeedViewModel.errorMessage}',
                        style: const TextStyle(
                          color: Colors.red,
                        ),
                      ),
                    )
                    : groupFeedViewModel.groupPosts.isEmpty
                    ? const Center(
                      child: Text(
                        'لا توجد منشورات في هذه المجموعة حالياً. كن أول من ينشر!',
                      ),
                    )
                    : ListView.builder(
                      itemCount:
                          groupFeedViewModel.groupPosts.length,
                      itemBuilder: (context, index) {
                        final post =
                            groupFeedViewModel.groupPosts[index];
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
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundImage:
                                          NetworkImage(
                                            post.userAvatarUrl,
                                          ),
                                    ),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,
                                      children: [
                                        Text(
                                          post.userName,
                                          style: const TextStyle(
                                            fontWeight:
                                                FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          post.timeAgo,
                                          style: TextStyle(
                                            color:
                                                Colors.grey[600],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  post.content,
                                  style: const TextStyle(
                                    fontSize: 15,
                                  ),
                                ),
                                if (post.imageUrl != null) ...[
                                  const SizedBox(height: 10),
                                  ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(8),
                                    child: Image.network(
                                      post.imageUrl!,
                                      width: double.infinity,
                                      height: 200,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (
                                            context,
                                            error,
                                            stackTrace,
                                          ) => Container(
                                            height: 200,
                                            color:
                                                Colors.grey[300],
                                            child: const Center(
                                              child: Icon(
                                                Icons
                                                    .broken_image,
                                                color:
                                                    Colors.grey,
                                              ),
                                            ),
                                          ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment
                                          .spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.favorite_border,
                                          color:
                                              Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          '${post.likesCount} إعجاب',
                                        ),
                                      ],
                                    ),
                                    // TextButton.icon(
                                    //   onPressed: () {
                                    //     // Navigate to comments for this group post
                                    //   },
                                    //   icon: Icon(Icons.comment_outlined, color: Theme.of(context).colorScheme.secondary),
                                    //   label: Text('${post.commentsCount} تعليق'),
                                    // ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
          ),
          // حقل إدخال منشور جديد
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _postContentController,
                    decoration: InputDecoration(
                      hintText:
                          'اكتب منشوراً جديداً للمجموعة...',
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
                  onPressed: _addGroupPost,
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
