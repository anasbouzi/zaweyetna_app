import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:zaweyetna_app/features/groups/data/model/group.dart';
import 'package:zaweyetna_app/features/groups/presentation/pages/create_group_screen.dart';
import 'package:zaweyetna_app/features/groups/presentation/pages/group_feed_screen.dart';
import 'package:zaweyetna_app/features/groups/presentation/providers/groups_view_model.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = Provider.of<GroupsViewModel>(
        context,
        listen: false,
      );
      if (viewModel.groups.isEmpty) {
        viewModel.fetchGroups();
      }
    });
  }

  Future<void> _refreshGroups() {
    return Provider.of<GroupsViewModel>(
      context,
      listen: false,
    ).fetchGroups();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المجموعات الدراسية'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed:
                () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CreateGroupScreen(),
                  ),
                ),
          ),
        ],
      ),
      body: Consumer<GroupsViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading && viewModel.groups.isEmpty) {
            return _buildShimmerList();
          }
          if (viewModel.errorMessage != null &&
              viewModel.groups.isEmpty) {
            return Center(
              child: Text('خطأ: ${viewModel.errorMessage}'),
            );
          }
          if (viewModel.groups.isEmpty) {
            return const Center(
              child: Text('لا توجد مجموعات حالياً.'),
            );
          }
          return RefreshIndicator(
            onRefresh: _refreshGroups,
            child: ListView.builder(
              padding: const EdgeInsets.all(12.0),
              itemCount: viewModel.groups.length,
              itemBuilder: (context, index) {
                final group = viewModel.groups[index];
                return _buildGroupCard(group, context);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildGroupCard(Group group, BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap:
            () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => GroupFeedScreen(group: group),
              ),
            ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundImage: CachedNetworkImageProvider(
                  group.imageUrl ??
                      'https://placehold.co/100/A0BFE0/FFFFFF?text=${group.name[0]}',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      group.description ??
                          'لا يوجد وصف لهذه المجموعة.',
                      style: textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.person_outline,
                          size: 14,
                          color: colorScheme.secondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'بواسطة ${group.creatorName}',
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.people_outline,
                          size: 14,
                          color: colorScheme.secondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${group.membersCount} أعضاء',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerList() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: const EdgeInsets.all(12.0),
        itemCount: 6,
        itemBuilder:
            (_, __) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    const CircleAvatar(radius: 30),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 150,
                            height: 16,
                            color: Colors.white,
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: double.infinity,
                            height: 12,
                            color: Colors.white,
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 200,
                            height: 12,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ),
    );
  }
}
