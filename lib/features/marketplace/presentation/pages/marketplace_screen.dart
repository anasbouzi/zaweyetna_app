import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:zaweyetna_app/features/marketplace/data/model/ad_model.dart';
import 'package:zaweyetna_app/features/marketplace/presentation/pages/ad_details_screen.dart';
import 'package:zaweyetna_app/features/marketplace/presentation/providers/marketplace_view_model.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() =>
      _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = Provider.of<MarketplaceViewModel>(
        context,
        listen: false,
      );
      if (viewModel.ads.isEmpty) {
        viewModel.fetchAds();
      }
    });
  }

  Future<void> _refreshAds() {
    return Provider.of<MarketplaceViewModel>(
      context,
      listen: false,
    ).fetchAds();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('السوق الطلابي'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed:
                () => Navigator.of(context).pushNamed('/add_ad'),
          ),
        ],
      ),
      body: Consumer<MarketplaceViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading && viewModel.ads.isEmpty) {
            return _buildShimmerGrid();
          }
          if (viewModel.errorMessage != null &&
              viewModel.ads.isEmpty) {
            return Center(
              child: Text('خطأ: ${viewModel.errorMessage}'),
            );
          }
          if (viewModel.ads.isEmpty) {
            return const Center(
              child: Text('لا توجد إعلانات حالياً.'),
            );
          }
          return RefreshIndicator(
            onRefresh: _refreshAds,
            child: GridView.builder(
              padding: const EdgeInsets.all(12.0),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12.0,
                    mainAxisSpacing: 12.0,
                    childAspectRatio:
                        0.75, // Adjust aspect ratio for better look
                  ),
              itemCount: viewModel.ads.length,
              itemBuilder: (context, index) {
                final ad = viewModel.ads[index];
                return _buildAdCard(ad, context);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildAdCard(Ad ad, BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 3,
      shadowColor: Colors.black.withOpacity(0.1),
      child: InkWell(
        onTap:
            () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AdDetailsScreen(ad: ad),
              ),
            ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Hero(
                tag: 'ad_image_${ad.id}',
                child: CachedNetworkImage(
                  imageUrl:
                      ad.imageUrl ??
                      'https://placehold.co/400x400/A0BFE0/FFFFFF?text=Item',
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder:
                      (context, url) => Shimmer.fromColors(
                        baseColor: Colors.grey[300]!,
                        highlightColor: Colors.grey[100]!,
                        child: Container(color: Colors.white),
                      ),
                  errorWidget:
                      (context, url, error) => Container(
                        color: Colors.grey.shade200,
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: Colors.grey.shade400,
                          size: 40,
                        ),
                      ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ad.title,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${ad.price.toStringAsFixed(2)} ريال',
                    style: textTheme.bodyLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(ad.timeAgo, style: textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(12.0),
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12.0,
            mainAxisSpacing: 12.0,
            childAspectRatio: 0.75,
          ),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Card(
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Container(color: Colors.white)),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 80,
                        height: 16,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 60,
                        height: 12,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
