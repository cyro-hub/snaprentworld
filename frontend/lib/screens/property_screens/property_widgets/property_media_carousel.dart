import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/screens/property_screens/property_widgets/property_video_player.dart';

class PropertyMediaCarousel extends ConsumerStatefulWidget {
  final List<Map<String, String>> combinedMedia;
  const PropertyMediaCarousel({super.key, required this.combinedMedia});

  @override
  ConsumerState<PropertyMediaCarousel> createState() =>
      _PropertyMediaCarouselScreenState();
}

class _PropertyMediaCarouselScreenState
    extends ConsumerState<PropertyMediaCarousel> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(child: _buildMediaCarousel(widget.combinedMedia));
  }

  Widget _buildMediaCarousel(List<Map<String, String>> combinedMedia) {
    return Stack(
      children: [
        PageView.builder(
          controller: _pageController,
          itemCount: combinedMedia.length,
          onPageChanged: (index) {
            setState(() => _currentPage = index);
          },
          itemBuilder: (context, index) {
            final mediaItem = combinedMedia[index];
            final mediaType = mediaItem['type'];
            final mediaUrl = mediaItem['url']!;

            if (mediaType == 'video') {
              return VideoPlayerWithControls(videoUrl: mediaUrl);
            } else {
              return CachedNetworkImage(
                imageUrl: mediaUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                placeholder: (context, url) => Container(
                  color: Colors.grey[300],
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[300],
                  child: const Center(
                    child: Icon(Icons.broken_image, size: 50),
                  ),
                ),
              );
            }
          },
        ),

        // Navigation Arrows
        _buildArrowButton(Icons.arrow_back_ios, Alignment.centerLeft, () {
          if (_currentPage > 0) {
            _pageController.previousPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          }
        }),
        _buildArrowButton(Icons.arrow_forward_ios, Alignment.centerRight, () {
          if (_currentPage < combinedMedia.length - 1) {
            _pageController.nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          }
        }),

        // Indicators
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              combinedMedia.length,
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentPage == index ? 12 : 8,
                height: _currentPage == index ? 12 : 8,
                decoration: BoxDecoration(
                  color: _currentPage == index ? Colors.white : Colors.white54,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildArrowButton(
    IconData icon,
    Alignment alignment,
    VoidCallback onTap,
  ) {
    final isRTL = Directionality.of(context) == TextDirection.rtl;
    return Positioned.fill(
      child: Align(
        alignment: alignment,
        child: Transform.rotate(
          angle: isRTL ? math.pi : 0,
          child: IconButton(
            icon: Icon(icon, color: Colors.white, size: 30),
            onPressed: onTap,
          ),
        ),
      ),
    );
  }
}
