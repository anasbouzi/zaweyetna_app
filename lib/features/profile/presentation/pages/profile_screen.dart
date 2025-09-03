import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:zaweyetna_app/core/theme/app_theme.dart';
import 'package:zaweyetna_app/features/auth/presentation/providers/auth_viewmodel.dart';
import 'package:zaweyetna_app/features/home/data/models/post_model.dart';
import 'package:zaweyetna_app/features/home/presentation/pages/comments_screen.dart';
import 'package:zaweyetna_app/features/home/presentation/providers/home_view_model.dart';
import 'package:zaweyetna_app/features/marketplace/data/model/ad_model.dart';
import 'package:zaweyetna_app/features/marketplace/presentation/pages/ad_details_screen.dart';
import 'package:zaweyetna_app/features/marketplace/presentation/providers/marketplace_view_model.dart';
import 'package:zaweyetna_app/features/profile/data/model/app_user.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Fetch user-specific data after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authViewModel = Provider.of<AuthViewModel>(
        context,
        listen: false,
      );
      if (authViewModel.currentUser != null) {
        final userId = authViewModel.currentUser!.id;
        // Fetch posts created by the user
        Provider.of<HomeViewModel>(
          context,
          listen: false,
        ).fetchUserPosts(userId);
        // Fetch ads created by the user
        Provider.of<MarketplaceViewModel>(
          context,
          listen: false,
        ).fetchUserAds(userId);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = Provider.of<AuthViewModel>(context);

    // Show loading indicator while auth state is being determined
    if (authViewModel.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Show login prompt if user is not authenticated
    if (!authViewModel.isAuthenticated ||
        authViewModel.currentUser == null) {
      return const Scaffold(
        body: Center(
          child: Text("الرجاء تسجيل الدخول لعرض ملفك الشخصي."),
        ),
      );
    }

    final user = authViewModel.currentUser!;

    // Main profile UI
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [_buildSliverAppBar(user, context)];
        },
        body: Column(
          children: [
            _buildStatsRow(user, context),
            _buildTabBar(),
            // **FIX:** Use Expanded to make TabBarView fill the remaining space
            Expanded(child: _buildTabBarView()),
          ],
        ),
      ),
    );
  }

  // Builds the collapsing app bar with the user's avatar and name
  SliverAppBar _buildSliverAppBar(
    AppUser user,
    BuildContext context,
  ) {
    final textTheme = Theme.of(context).textTheme;
    return SliverAppBar(
      expandedHeight: 240.0,
      floating: false,
      pinned: true,
      stretch: true,
      backgroundColor: AppTheme.primaryColor,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: Text(
          user.name ?? 'مستخدم',
          style: textTheme.titleLarge?.copyWith(
            color: Colors.white,
          ),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl:
                  user.avatarUrl ??
                  'https://placehold.co/400/A0BFE0/FFFFFF?text=User',
              fit: BoxFit.cover,
              errorWidget:
                  (context, url, error) => const Icon(
                    Icons.person,
                    size: 80,
                    color: Colors.white54,
                  ),
            ),
            // Gradient overlay for better text readability
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(0.0, 0.5),
                  end: Alignment.center,
                  colors: <Color>[
                    Color(0x60000000),
                    Color(0x00000000),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
          onPressed: () async {
            await Provider.of<AuthViewModel>(
              context,
              listen: false,
            ).logout();
            // Navigate to login screen after logout
            Navigator.of(context).pushReplacementNamed('/login');
          },
        ),
      ],
    );
  }

  // Builds the row showing user statistics (major, year, reputation)
  Widget _buildStatsRow(AppUser user, BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 12.0,
        horizontal: 16.0,
      ),
      color: AppTheme.surfaceColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            context,
            Icons.school_outlined,
            "التخصص",
            user.major ?? 'غير محدد',
          ),
          _buildStatItem(
            context,
            Icons.calendar_today_outlined,
            "السنة",
            user.year ?? 'N/A',
          ),
          _buildStatItem(
            context,
            Icons.star_border_outlined,
            "السمعة",
            user.reputation.toString(),
          ),
        ],
      ),
    );
  }

  // Helper widget for a single statistic item
  Widget _buildStatItem(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      children: <Widget>[
        Icon(icon, color: AppTheme.primaryColor),
        const SizedBox(height: 4),
        Text(label, style: textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(
          value,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  TabBar _buildTabBar() {
    return TabBar(
      controller: _tabController,
      labelColor: AppTheme.primaryColor,
      unselectedLabelColor: AppTheme.subtleTextColor,
      indicatorColor: AppTheme.primaryColor,
      tabs: const [
        Tab(
          text: 'منشوراتي',
          icon: Icon(Icons.article_outlined),
        ),
        Tab(
          text: 'إعلاناتي',
          icon: Icon(Icons.storefront_outlined),
        ),
      ],
    );
  }

  // Builds the TabBarView containing the user's posts and ads
  Widget _buildTabBarView() {
    return TabBarView(
      controller: _tabController,
      children: [_buildPostsTab(), _buildAdsTab()],
    );
  }

  // Tab for displaying user's posts
  Widget _buildPostsTab() {
    return Consumer<HomeViewModel>(
      builder: (context, homeViewModel, child) {
        if (homeViewModel.isLoading) return _buildShimmerList();
        if (homeViewModel.userPosts.isEmpty) {
          return const Center(
            child: Text('ليس لديك أي منشورات بعد.'),
          );
        }
        return RefreshIndicator(
          onRefresh: () {
            final userId =
                Provider.of<AuthViewModel>(
                  context,
                  listen: false,
                ).currentUser!.id;
            return homeViewModel.fetchUserPosts(userId);
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: homeViewModel.userPosts.length,
            itemBuilder: (context, index) {
              return _buildPostCard(
                homeViewModel.userPosts[index],
                context,
              );
            },
          ),
        );
      },
    );
  }

  // Tab for displaying user's ads
  Widget _buildAdsTab() {
    return Consumer<MarketplaceViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.isLoading) return _buildShimmerGrid();
        if (viewModel.userAds.isEmpty) {
          return const Center(
            child: Text('ليس لديك أي إعلانات بعد.'),
          );
        }
        return RefreshIndicator(
          onRefresh: () {
            final userId =
                Provider.of<AuthViewModel>(
                  context,
                  listen: false,
                ).currentUser!.id;
            return viewModel.fetchUserAds(userId);
          },
          child: GridView.builder(
            padding: const EdgeInsets.all(12.0),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12.0,
                  mainAxisSpacing: 12.0,
                  childAspectRatio: 0.75,
                ),
            itemCount: viewModel.userAds.length,
            itemBuilder: (context, index) {
              return _buildAdCard(
                viewModel.userAds[index],
                context,
              );
            },
          ),
        );
      },
    );
  }

  // Card for a single post
  Widget _buildPostCard(Post post, BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 6,
      ),
      child: ListTile(
        title: Text(
          post.content,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${post.likesCount} إعجابات • ${post.commentsCount} تعليقات',
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CommentsScreen(post: post),
              ),
            ),
      ),
    );
  }

  // Card for a single ad
  Widget _buildAdCard(Ad ad, BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap:
            () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AdDetailsScreen(ad: ad),
              ),
            ),
        child: GridTile(
          footer: GridTileBar(
            backgroundColor: Colors.black45,
            title: Text(
              ad.title,
              style: textTheme.labelMedium?.copyWith(
                color: Colors.white,
              ),
            ),
            subtitle: Text(
              '${ad.price.toStringAsFixed(2)} ريال',
              style: textTheme.bodySmall?.copyWith(
                color: Colors.white,
              ),
            ),
          ),
          child: CachedNetworkImage(
            imageUrl:
                ad.imageUrl ??
                'https://placehold.co/400/A0BFE0/FFFFFF?text=Item',
            fit: BoxFit.cover,
            errorWidget:
                (context, url, error) =>
                    const Icon(Icons.broken_image),
          ),
        ),
      ),
    );
  }

  // Shimmer loading indicator for list view
  Widget _buildShimmerList() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        itemCount: 5,
        itemBuilder:
            (_, __) => Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(radius: 24.0),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 16.0,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 8.0),
                        Container(
                          width: 100.0,
                          height: 12.0,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      ),
    );
  }

  // Shimmer loading indicator for grid view
  Widget _buildShimmerGrid() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: GridView.builder(
        padding: const EdgeInsets.all(12.0),
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.0,
              mainAxisSpacing: 12.0,
              childAspectRatio: 0.75,
            ),
        itemCount: 4,
        itemBuilder: (context, index) {
          return Card(child: Container(color: Colors.white));
        },
      ),
    );
  }
}
