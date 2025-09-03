import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zaweyetna_app/features/auth/presentation/providers/auth_viewmodel.dart';
import 'package:zaweyetna_app/features/marketplace/data/model/ad_model.dart';

class AdDetailsScreen extends StatelessWidget {
  final Ad ad;

  const AdDetailsScreen({super.key, required this.ad});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isOwner =
        Provider.of<AuthViewModel>(
          context,
          listen: false,
        ).currentUser?.id ==
        ad.userId;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300.0,
            pinned: true,
            stretch: true,
            backgroundColor: colorScheme.primary,
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Hero(
                tag: 'ad_image_${ad.id}',
                child: CachedNetworkImage(
                  imageUrl:
                      ad.imageUrl ??
                      'https://placehold.co/600x400/A0BFE0/FFFFFF?text=Item',
                  fit: BoxFit.cover,
                  errorWidget:
                      (context, url, error) => Container(
                        color: Colors.grey.shade200,
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: Colors.grey.shade400,
                          size: 60,
                        ),
                      ),
                ),
              ),
            ),
            actions: [
              if (isOwner)
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {
                    /* Add delete logic */
                  },
                ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ad.title,
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${ad.price.toStringAsFixed(2)} ريال',
                    style: textTheme.headlineSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow(
                    Icons.category_outlined,
                    'التصنيف',
                    ad.category,
                    context,
                  ),
                  if (ad.location != null)
                    _buildInfoRow(
                      Icons.location_on_outlined,
                      'الموقع',
                      ad.location!,
                      context,
                    ),
                  _buildInfoRow(
                    Icons.access_time_outlined,
                    'نُشر',
                    ad.timeAgo,
                    context,
                  ),
                  const Divider(height: 40),
                  Text('الوصف', style: textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    ad.description ?? 'لا يوجد وصف متاح.',
                    style: textTheme.bodyLarge?.copyWith(
                      height: 1.5,
                    ),
                  ),
                  const Divider(height: 40),
                  Text(
                    'معلومات البائع',
                    style: textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  _buildSellerCard(context),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.message_outlined),
          label: const Text('تواصل مع البائع'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
    BuildContext context,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(
            icon,
            color: Theme.of(context).colorScheme.secondary,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSellerCard(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(
        context,
      ).colorScheme.primary.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundImage: CachedNetworkImageProvider(
                ad.userAvatarUrl,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                ad.userName,
                style: Theme.of(context).textTheme.titleMedium,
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
    );
  }
}
