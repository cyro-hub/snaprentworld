import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/l10n/app_localizations.dart';

import 'package:snaprent/screens/tab_screens/reels_widget/reel_ads_widget.dart';
import 'package:video_player/video_player.dart';
import 'package:shimmer/shimmer.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'package:snaprent/core/controllers/reels_controller.dart';
import 'package:snaprent/core/services/reel_ads_service.dart';
import 'package:snaprent/screens/tab_screens/reels_widget/reel_actions.dart';
import 'package:snaprent/screens/tab_screens/reels_widget/reel_gradient.dart';
import 'package:snaprent/screens/tab_screens/reels_widget/reel_property_info.dart';
import 'package:snaprent/screens/tab_screens/reels_widget/reel_seek.dart';
import 'package:snaprent/screens/tab_screens/reels_widget/reels_search.dart';

class PropertyReelsScreen extends ConsumerStatefulWidget {
  const PropertyReelsScreen({super.key});

  @override
  ConsumerState<PropertyReelsScreen> createState() => _PropertyReelsState();
}

class _PropertyReelsState extends ConsumerState<PropertyReelsScreen>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  final PageController _pageController = PageController();
  final Map<int, VideoPlayerController> _controllers = {};
  int _currentPage = 0;
  bool _isVisible = true;
  bool _isShowingAd = false;

  int _gatedReelIndex = -1;
  int _lastAdIndex = -1;
  final int _adFrequency = 3;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref
          .read(reelControllerProvider.notifier)
          .fetchReels(isInitialLoad: true);

      ref.read(reelAdsProvider);

      _initVideo(0, autoplay: true);
      _initVideo(1);
      _initVideo(2);
    });

    _pageController.addListener(_pageControllerListener);
  }

  void _pageControllerListener() {
    final newPage = _pageController.page?.round() ?? _currentPage;

    if (_currentPage != newPage) {
      _onPageChanged(newPage);
    }

    if (_pageController.position.pixels >=
        _pageController.position.maxScrollExtent - 200) {
      ref.read(reelControllerProvider.notifier).fetchReels();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.removeListener(_pageControllerListener);
    _pageController.dispose();
    for (final c in _controllers.values) c.dispose();
    _controllers.clear();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    final controller = _controllers[_currentPage];
    if (controller != null) {
      if (state == AppLifecycleState.resumed && _isVisible && !_isShowingAd) {
        controller.play();
      } else if (state == AppLifecycleState.paused) {
        controller.pause();
      }
    }
  }

  Future<void> _initVideo(int index, {bool autoplay = false}) async {
    final properties = ref.read(reelControllerProvider).reels;

    if (_controllers.containsKey(index)) {
      final controller = _controllers[index];

      if (autoplay &&
          index == _currentPage &&
          controller != null &&
          controller.value.isInitialized &&
          _isVisible &&
          !controller.value.isPlaying &&
          !_isShowingAd &&
          index != _gatedReelIndex) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && controller.value.isInitialized) {
            controller.play();
          }
        });
      }
      return;
    }

    if (index < 0 || index >= properties.length) return;

    final videoUrl = properties[index].videoUrl;
    if (videoUrl == null) return;

    final controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
    _controllers[index] = controller;

    try {
      await controller.initialize();
      controller.setLooping(true);
      if (!mounted) return;

      setState(() {});

      if (autoplay &&
          index == _currentPage &&
          _isVisible &&
          !_isShowingAd &&
          index != _gatedReelIndex) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && controller.value.isInitialized) {
            controller.play();
          }
        });
      }
    } catch (e) {
      _controllers.remove(index)?.dispose();
      if (mounted) setState(() {});
    }
  }

  void _disposeFar(int currentIndex) {
    final toDispose = <int>[];
    for (final key in _controllers.keys) {
      if ((key - currentIndex).abs() > 2) {
        _controllers[key]?.dispose();
        toDispose.add(key);
      }
    }
    for (final key in toDispose) _controllers.remove(key);
  }

  void _handleRotationDiscClick() {
    final currentController = _controllers[_currentPage];
    if (currentController != null && currentController.value.isPlaying) {
      currentController.pause();
    }
  }

  void _onPageChanged(int newPage) async {
    if (!mounted) return;

    final oldPage = _currentPage;
    setState(() => _currentPage = newPage);

    _controllers[oldPage]?.pause();
    _disposeFar(newPage);

    final properties = ref.read(reelControllerProvider).reels;
    if (newPage >= properties.length) return;

    if (newPage > 0 &&
        newPage % _adFrequency == 0 &&
        newPage != _lastAdIndex &&
        !_isShowingAd) {
      setState(() {
        _gatedReelIndex = newPage;
      });
      _controllers[newPage]?.pause();
    } else {
      if (_gatedReelIndex == newPage) {
        setState(() {
          _gatedReelIndex = -1;
        });
      }
      _initVideo(newPage, autoplay: true);
    }

    _initVideo(newPage + 1);
    _initVideo(newPage - 1);
    _initVideo(newPage + 2);
    _initVideo(newPage - 2);
  }

  Future<void> showAdBeforeNextReel(int adIndex) async {
    if (!mounted) return;

    final adService = ref.read(reelAdsProvider);

    if (!adService.isAdReady) {
      return;
    }

    setState(() {
      _isShowingAd = true;
    });

    adService.showRewardedAd(
      onUserRewarded: () {
        if (!mounted) return;
        _lastAdIndex = adIndex;

        setState(() {
          _gatedReelIndex = -1;
        });
      },
      onAdClosed: () {
        if (!mounted) return;

        setState(() {
          _isShowingAd = false;
        });

        if (_gatedReelIndex == -1) {
          _resumeCurrentVideo();
        }
      },
    );
  }

  void _handleAdSkip(int index) {
    if (!mounted) return;

    _lastAdIndex = index + 6;

    setState(() {
      _gatedReelIndex = -1;
    });

    _resumeCurrentVideo();
  }

  void _resumeCurrentVideo() {
    final controller = _controllers[_currentPage];
    if (controller != null && controller.value.isInitialized && _isVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && controller.value.isInitialized) {
          controller.play();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final state = ref.watch(reelControllerProvider);
    final properties = state.reels;

    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (state.isLoading && properties.isEmpty)
            const Center(child: CircularProgressIndicator(color: Colors.white))
          else if (properties.isEmpty)
            Center(
              child: Text(
                l10n.noReelsAvailable,
                style: const TextStyle(color: Colors.white),
              ),
            )
          else
            Positioned.fill(
              child: VisibilityDetector(
                key: const Key('reels_screen'),
                onVisibilityChanged: (info) {
                  final visible = info.visibleFraction > 0.5;
                  if (visible != _isVisible && mounted) {
                    _isVisible = visible;
                    if (_isVisible && _gatedReelIndex != _currentPage) {
                      _resumeCurrentVideo();
                    } else {
                      _controllers[_currentPage]?.pause();
                    }
                  }
                },
                child: PageView.builder(
                  controller: _pageController,
                  scrollDirection: Axis.vertical,
                  itemCount: properties.length + (state.isFetchingMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= properties.length) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      );
                    }

                    final controller = _controllers[index];
                    final property = properties[index];

                    if (controller == null || !controller.value.isInitialized) {
                      _initVideo(index, autoplay: index == _currentPage);
                      return _buildShimmerReel();
                    }

                    final reelContent = GestureDetector(
                      onTap: () {
                        if (_gatedReelIndex == _currentPage) return;

                        if (!mounted) return;
                        if (controller.value.isPlaying) {
                          controller.pause();
                        } else if (_isVisible) {
                          controller.play();
                        }
                        setState(() {});
                      },
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox(
                              width: controller.value.size.width,
                              height: controller.value.size.height,
                              child: VideoPlayer(controller),
                            ),
                          ),
                          gradient(),

                          if (_gatedReelIndex != index) ...[
                            propertyInfo(property),
                            ReelActionsWidget(
                              reel: property,
                              onRotationDiscClick: _handleRotationDiscClick,
                            ),
                            if (controller.value.isInitialized)
                              seekBar(controller),
                          ],

                          if (!controller.value.isPlaying &&
                              !_isShowingAd &&
                              _gatedReelIndex != index)
                            const Center(
                              child: Icon(
                                Icons.pause,
                                color: Colors.white70,
                                size: 40,
                                shadows: [
                                  Shadow(
                                    blurRadius: 10.0,
                                    color: Colors.black87,
                                    offset: Offset(3.0, 3.0),
                                  ),
                                ],
                              ),
                            ),

                          if (_gatedReelIndex == index)
                            buildGatedReelWidget(
                              index: index,
                              onWatchAdPressed: showAdBeforeNextReel,
                              onSkipPressed: _handleAdSkip,
                              context: context,
                            ),
                        ],
                      ),
                    );

                    if (index == _currentPage && _isShowingAd) {
                      return _buildShimmerReel();
                    }

                    return reelContent;
                  },
                ),
              ),
            ),
          const ReelsSearchBar(),
        ],
      ),
    );
  }

  Widget _buildShimmerReel() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[800]!,
      highlightColor: Colors.grey[700]!,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(color: Colors.black),
          Positioned(
            left: 20,
            bottom: 120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 16,
                  width: 150,
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 8),
                ),
                Container(height: 12, width: 200, color: Colors.white),
              ],
            ),
          ),
          Positioned(
            right: 20,
            bottom: 120,
            child: Column(
              children: [
                Container(
                  height: 50,
                  width: 50,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  margin: const EdgeInsets.only(bottom: 20),
                ),
                Container(
                  height: 50,
                  width: 50,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
