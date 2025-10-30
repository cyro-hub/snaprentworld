import 'package:flutter/material.dart';
import 'package:snaprent/core/extensions.dart';

Widget propertyInfo(dynamic property) => Directionality(
  textDirection: TextDirection.ltr,
  child: Positioned(
    bottom: 80,
    left: 8,
    right: 80,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          property.title ?? '',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          property.description ?? '',
          style: const TextStyle(color: Colors.white),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Text(
          '${property.paymentFrequency.toString().capitalize() ?? ""} • '
          '${property.currency ?? ''}${property.rentAmount ?? ''}',
          style: const TextStyle(
            color: Colors.green,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            ...List.generate(5, (index) {
              final starIndex = index + 1;

              if ((property.averageRating).toDouble() >= starIndex) {
                // Full star
                return const Icon(Icons.star, color: Colors.amber, size: 16);
              } else if ((property.averageRating).toDouble() + 0.5 >=
                  starIndex) {
                // Half star
                return const Icon(
                  Icons.star_half,
                  color: Colors.amber,
                  size: 16,
                );
              } else {
                // Empty star
                return const Icon(
                  Icons.star_border,
                  color: Colors.amber,
                  size: 16,
                );
              }
            }),
            const SizedBox(width: 12),
            Text(
              '${(property.size ?? "0").toString().toSqm()}',
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ],
    ),
  ),
);
