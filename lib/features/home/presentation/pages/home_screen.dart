import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zaweyetna_app/features/auth/presentation/providers/auth_viewmodel.dart';
import 'package:zaweyetna_app/features/home/data/models/post_model.dart';
import 'package:zaweyetna_app/features/home/presentation/pages/comments_screen.dart';
import 'package:zaweyetna_app/features/home/presentation/providers/home_view_model.dart';
import 'package:zaweyetna_app/features/home/presentation/widgets/poll_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final homeViewModel = Provider.of<HomeViewModel>(
        context,
        listen: false,
      );
      if (homeViewModel.posts.isEmpty) {
        homeViewModel.fetchPosts();
      }
    });
  }

  Future<void> _refreshPosts() {
    return Provider.of<HomeViewModel>(
      context,
      listen: false,
    ).fetchPosts();
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = Provider.of<AuthViewModel>(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'مرحباً، ${authViewModel.currentUser?.name?.split(' ').first ?? 'طالب'}!',
          style: textTheme.headlineSmall?.copyWith(
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed:
                () => Navigator.of(
                  context,
                ).pushNamed('/create_post'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshPosts,
        child: Consumer<HomeViewModel>(
          builder: (context, homeViewModel, child) {
            if (homeViewModel.isLoading &&
                homeViewModel.posts.isEmpty) {
              return _buildShimmerFeed();
            }
            if (homeViewModel.errorMessage != null &&
                homeViewModel.posts.isEmpty) {
              return Center(
                child: Text(
                  'خطأ: ${homeViewModel.errorMessage}',
                ),
              );
            }
            if (homeViewModel.posts.isEmpty) {
              return const Center(
                child: Text(
                  'لا توجد منشورات حالياً. كن أول من ينشر!',
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: homeViewModel.posts.length,
              itemBuilder: (context, index) {
                final post = homeViewModel.posts[index];
                return _buildPostCard(post, context);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildPostCard(Post post, BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final homeViewModel = Provider.of<HomeViewModel>(
      context,
      listen: false,
    );

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 8,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundImage: CachedNetworkImageProvider(
                    post.userAvatarUrl,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.userName,
                        style: textTheme.titleMedium,
                      ),
                      Text(
                        post.timeAgo,
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.more_vert),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Text(
              post.content,
              style: textTheme.bodyLarge,
            ),
          ),
          if (post.type == 'poll' && post.options != null)
            PollWidget(
              post: post,
              onVote:
                  (optionId) => homeViewModel.submitVote(
                    postId: post.id,
                    optionId: optionId,
                  ),
            )
          else if (post.imageUrl != null)
            CachedNetworkImage(
              imageUrl: post.imageUrl!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: 250,
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed:
                      () => homeViewModel.toggleLike(
                        post.id,
                        post.isLikedByCurrentUser,
                      ),
                  icon: Icon(
                    post.isLikedByCurrentUser
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color:
                        post.isLikedByCurrentUser
                            ? Colors.redAccent
                            : Colors.grey,
                  ),
                  label: Text('${post.likesCount}'),
                ),
                TextButton.icon(
                  onPressed:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => CommentsScreen(post: post),
                        ),
                      ),
                  icon: const Icon(
                    Icons.comment_outlined,
                    color: Colors.grey,
                  ),
                  label: Text('${post.commentsCount}'),
                ),
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.share_outlined,
                    color: Colors.grey,
                  ),
                  label: const Text('مشاركة'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerFeed() {
    // ... (Shimmer UI remains the same)
    return const Center(child: CircularProgressIndicator());
  }
}
