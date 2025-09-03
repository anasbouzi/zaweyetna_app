import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zaweyetna_app/features/groups/data/model/group.dart';
import 'package:zaweyetna_app/features/groups/presentation/pages/group_feed_screen.dart';
import 'package:zaweyetna_app/features/home/data/models/post_model.dart';
import 'package:zaweyetna_app/features/home/presentation/pages/comments_screen.dart';
import 'package:zaweyetna_app/features/search/presentation/providers/search_view_model.dart';
import 'package:zaweyetna_app/features/study_files/data/model/study_file.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SearchViewModel>(
        context,
        listen: false,
      ).clearSearch();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    if (query.isNotEmpty) {
      Provider.of<SearchViewModel>(
        context,
        listen: false,
      ).performSearch(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchViewModel = Provider.of<SearchViewModel>(
      context,
    );
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'ابحث عن منشورات، ملفات، مجموعات...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.white70),
          ),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
          ),
          onSubmitted: _performSearch,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed:
                () => _performSearch(_searchController.text),
          ),
        ],
      ),
      body:
          searchViewModel.isLoading
              ? const Center(child: CircularProgressIndicator())
              : searchViewModel.errorMessage != null
              ? Center(
                child: Text(
                  'خطأ: ${searchViewModel.errorMessage}',
                ),
              )
              : searchViewModel.currentQuery.isEmpty
              ? _buildInitialState(textTheme)
              : searchViewModel.searchResults.isEmpty
              ? Center(
                child: Text(
                  'لا توجد نتائج لـ "${searchViewModel.currentQuery}"',
                ),
              )
              : ListView.builder(
                padding: const EdgeInsets.all(12.0),
                itemCount: searchViewModel.searchResults.length,
                itemBuilder: (context, index) {
                  final item =
                      searchViewModel.searchResults[index];
                  return _buildResultCard(item, context);
                },
              ),
    );
  }

  Widget _buildInitialState(TextTheme textTheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'ابحث في كل شيء',
            style: textTheme.headlineSmall?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
          Text(
            'اعثر على المنشورات، الملفات، والمجموعات بسهولة.',
            style: textTheme.titleMedium?.copyWith(
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(dynamic item, BuildContext context) {
    String title = '';
    String subtitle = '';
    String imageUrl = '';
    Widget leadingIcon = const Icon(Icons.error);
    Widget trailing = const Icon(
      Icons.arrow_forward_ios,
      size: 16,
    );
    VoidCallback onTap = () {};

    if (item is Post) {
      title = item.content;
      subtitle =
          'منشور بواسطة ${item.userName} • ${item.timeAgo}';
      imageUrl = item.userAvatarUrl;
      leadingIcon = CircleAvatar(
        backgroundImage: CachedNetworkImageProvider(imageUrl),
      );
      onTap =
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CommentsScreen(post: item),
            ),
          );
    } else if (item is Group) {
      title = item.name;
      subtitle = 'مجموعة • ${item.membersCount} أعضاء';
      imageUrl =
          item.imageUrl ??
          'https://placehold.co/100/A0BFE0/FFFFFF?text=${item.name[0]}';
      leadingIcon = CircleAvatar(
        backgroundImage: CachedNetworkImageProvider(imageUrl),
      );
      onTap =
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GroupFeedScreen(group: item),
            ),
          );
    } else if (item is StudyFile) {
      title = item.title;
      subtitle =
          'ملف بواسطة ${item.userName} • ${item.course ?? 'عام'}';
      leadingIcon = Icon(
        Icons.insert_drive_file_outlined,
        color: Theme.of(context).colorScheme.primary,
        size: 40,
      );
      onTap = () {
      };
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: leadingIcon,
        title: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: trailing,
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
      ),
    );
  }
}
