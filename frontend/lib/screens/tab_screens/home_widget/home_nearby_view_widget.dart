import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/models/home_state/property.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/screens/tab_screens/reels_widget/reel_gradient.dart';
import 'package:snaprent/screens/tab_screens/reels_widget/reel_property_info.dart';
import 'package:snaprent/screens/tab_screens/reels_widget/rotation_disc.dart';
import 'package:video_player/video_player.dart';
import 'package:snaprent/core/controllers/home_controller.dart';

class NearbyViewer extends StatefulWidget {
  final List<Property> stories;
  final int storyIndex;

  const NearbyViewer({
    super.key,
    required this.stories,
    required this.storyIndex,
  });

  @override
  State<NearbyViewer> createState() => _NearbyViewerState();
}

class _NearbyViewerState extends State<NearbyViewer>
    with WidgetsBindingObserver {
  late int _storyIndex;
  int _videoIndex = 0;
  VideoPlayerController? _controller;
  Duration? _lastPosition; // store last video position

  @override
  void initState() {
    super.initState();
    _storyIndex = widget.storyIndex;
    _initializeVideo();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (_controller?.value.isInitialized ?? false) {
      if (state == AppLifecycleState.paused) {
        _lastPosition = _controller?.value.position;
        _controller?.pause();
      } else if (state == AppLifecycleState.resumed) {
        if (_lastPosition != null) {
          _controller?.seekTo(_lastPosition!);
          _controller?.play();
          _lastPosition = null;
        } else {
          _controller?.play();
        }
      }
    }
  }

  void _initializeVideo() async {
    final videoList = widget.stories[_storyIndex].videos;
    final url =
        (videoList != null &&
            videoList.isNotEmpty &&
            _videoIndex < videoList.length)
        ? videoList[_videoIndex]
        : "";

    // Dispose old controller
    _controller?.dispose();

    if (url.isEmpty) {
      _goToNextStory();
      return;
    }

    _controller = VideoPlayerController.networkUrl(Uri.parse(url));

    try {
      await _controller!.initialize();

      if (_lastPosition != null) {
        _controller!.seekTo(_lastPosition!);
        _lastPosition = null;
      }

      _controller!.play();
      _controller!.setLooping(false);

      _controller!.addListener(() {
        if (mounted &&
            _controller!.value.isInitialized &&
            _controller!.value.position >= _controller!.value.duration) {
          _goToNextVideo();
        }
      });

      if (mounted) setState(() {});
    } catch (error) {
      _goToNextVideo();
    }
  }

  void _goToNextVideo() {
    final story = widget.stories[_storyIndex];

    if (story.videos != null &&
        story.videos!.isNotEmpty &&
        _videoIndex < story.videos!.length - 1) {
      setState(() {
        _videoIndex++;
        _initializeVideo();
      });
    } else {
      _goToNextStory();
    }
  }

  void _goToPreviousVideo() {
    if (_videoIndex > 0) {
      setState(() {
        _videoIndex--;
        _initializeVideo();
      });
    } else {
      _goToPreviousStory();
    }
  }

  void _goToNextStory() {
    if (_storyIndex < widget.stories.length - 1) {
      setState(() {
        _storyIndex++;
        _videoIndex = 0;
        _initializeVideo();
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  void _goToPreviousStory() {
    if (_storyIndex > 0) {
      setState(() {
        _storyIndex--;
        _videoIndex = 0;
        _initializeVideo();
      });
    }
  }

  String _timeAgo(DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inDays > 0) return "${diff.inDays}d ago";
    if (diff.inHours > 0) return "${diff.inHours}h ago";
    if (diff.inMinutes > 0) return "${diff.inMinutes}m ago";
    return "just now";
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lastPosition = _controller?.value.position;
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.stories[_storyIndex];
    final storyVideosLen = story.videos?.length ?? 0;

    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity! < 0) {
            _goToNextStory();
          } else if (details.primaryVelocity! > 0) {
            _goToPreviousStory();
          }
        },
        onTapUp: (details) {
          final width = MediaQuery.of(context).size.width;
          if (details.localPosition.dx < width / 2) {
            _goToPreviousVideo();
          } else {
            _goToNextVideo();
          }
        },
        child: Stack(
          children: [
            Center(
              child: (_controller?.value.isInitialized ?? false)
                  ? AspectRatio(
                      aspectRatio: _controller!.value.aspectRatio,
                      child: VideoPlayer(_controller!),
                    )
                  : const CircularProgressIndicator(color: Colors.white),
            ),
            gradient(),
            Positioned(
              top: 40,
              right: 16,
              child: InkWell(
                child: const Icon(Icons.close, color: Colors.white, size: 30),
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            Positioned(
              top: 20,
              left: 10,
              right: 10,
              child: Row(
                children: List.generate(
                  storyVideosLen,
                  (i) => Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      height: 2,
                      decoration: BoxDecoration(
                        color: i <= _videoIndex
                            ? Colors.white
                            : Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            propertyInfo(story),
            Positioned(
              top: 45,
              left: 10,
              right: 10,
              child: Text(
                "${l10n.posted} ${_timeAgo(DateTime.parse(story.createdAt.toString()))}",
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            Positioned(
              bottom: 80,
              right: 8,
              child: RotatingDisc(
                imageUrl: story.thumbnailUrl ?? '',
                propertyId: story.id,
                action: () {
                  if (_controller?.value.isPlaying ?? false) {
                    _controller?.pause();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void showStoryViewerDrawer(
  BuildContext context,
  WidgetRef ref,
  int storyIndex,
) async {
  final state = ref.read(homeControllerProvider);
  await showGeneralDialog(
    context: context,
    barrierLabel: "Nearby Drawer",
    barrierDismissible: true,
    barrierColor: Colors.black.withOpacity(0.9),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) {
      final double screenHeight = MediaQuery.of(context).size.height;
      final double screenWidth = MediaQuery.of(context).size.width;

      return Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          type: MaterialType.transparency,
          child: SizedBox(
            width: screenWidth,
            height: screenHeight,
            child: NearbyViewer(stories: state.stories, storyIndex: storyIndex),
          ),
        ),
      );
    },
    transitionBuilder: (_, animation, __, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}
