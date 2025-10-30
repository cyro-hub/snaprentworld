import 'package:flutter/material.dart';
import 'package:snaprent/l10n/app_localizations.dart';

class ReviewDisplayCard extends StatelessWidget {
  final Map<String, dynamic> review;

  const ReviewDisplayCard({Key? key, required this.review}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final int stars = review['stars'] as int;
    final String comment = review['comment'] as String;
    final String? author = review['user']["fullName"] as String?;
    final String? avatar = review['user']["image"] as String?;

    final l10n = AppLocalizations.of(context)!;

    return Material(
      borderRadius: BorderRadius.circular(12),
      color: Colors.white,
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // Add functionality here, e.g., view review details
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: (avatar != null && avatar.isNotEmpty)
                    ? NetworkImage(avatar)
                    : const AssetImage('assets/test/profile_pic.jpg')
                          as ImageProvider,
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            author ?? '${l10n.anonymous}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Row(
                          children: List.generate(5, (index) {
                            return Icon(
                              index < stars ? Icons.star : Icons.star_border,
                              color: Colors.amber,
                              size: 16,
                            );
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Bottom: Comment
                    Text(
                      comment,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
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
}
