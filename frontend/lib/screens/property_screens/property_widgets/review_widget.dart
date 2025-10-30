import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_controller.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/screens/property_screens/property_widgets/add_review_widget.dart';
import 'package:snaprent/screens/property_screens/property_widgets/property_analytics_widget.dart';
import 'package:snaprent/screens/property_screens/property_widgets/review_card_widget.dart';

class ReviewWidget extends ConsumerWidget {
  final String propertyId;

  const ReviewWidget({Key? key, required this.propertyId}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(propertyControllerProvider(propertyId));
    final notifier = ref.read(propertyControllerProvider(propertyId).notifier);

    final reviews = state.reviews ?? [];
    final meta = state.reviewMetaData ?? {};

    final currentPage = meta['page'] ?? 1;
    final totalPages = meta['totalPages'] ?? 1;
    final averageRating = (meta['averageRating'] ?? 1).toDouble();
    final viewCount = meta['viewCount'] ?? 1;
    final totalReviews = meta['totalReviews'] ?? 1;

    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(0.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${l10n.analytics}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            PropertyStatsWidget(
              views: viewCount,
              reviews: totalReviews,
              averageRating: averageRating,
            ),
            const SizedBox(height: 10),

            // Reviews header
            Text(
              '${l10n.reviews}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // No reviews placeholder
            if (reviews.isEmpty) Text('${l10n.noReviewsYetBeTheFirstToAddOne}'),

            // Display reviews
            ...reviews.map((review) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: ReviewDisplayCard(review: review),
              );
            }).toList(),

            // Load more button if there are more pages
            if (currentPage < totalPages)
              TextButton(
                onPressed: () async {
                  await notifier.fetchReviews(
                    loadMore: true,
                    currentPage: currentPage,
                  );
                },
                child: Center(child: Text("${l10n.more}")),
              ),

            const Divider(height: 30),

            // Add Review Widget
            AddReviewWidget(
              addReview: (comment, stars) {
                notifier.addRate(comment, stars);
              },
            ),
          ],
        ),
      ),
    );
  }
}
