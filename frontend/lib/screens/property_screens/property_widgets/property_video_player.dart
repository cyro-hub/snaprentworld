// snaprent/screens/property_screens/property_widgets/property_video_player.dart

import 'package:video_player/video_player.dart' as vp;
import 'package:flutter/material.dart';

class VideoPlayerWithControls extends StatefulWidget {
  final String videoUrl;

  const VideoPlayerWithControls({Key? key, required this.videoUrl})
    : super(key: key);

  @override
  VideoPlayerWithControlsState createState() => VideoPlayerWithControlsState();
}

class VideoPlayerWithControlsState extends State<VideoPlayerWithControls> {
  late vp.VideoPlayerController _videoController;
  late final VoidCallback _listener;

  @override
  void initState() {
    super.initState();
    _videoController = vp.VideoPlayerController.network(widget.videoUrl)
      ..initialize().then((_) {
        _videoController.play();
        if (mounted) setState(() {});
      });

    _listener = () {
      if (mounted) {
        setState(() {});
      }
    };
    _videoController.addListener(_listener);
  }

  @override
  void didUpdateWidget(covariant VideoPlayerWithControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.videoUrl != oldWidget.videoUrl) {
      _videoController.removeListener(_listener);
      _videoController.dispose();

      _videoController = vp.VideoPlayerController.network(widget.videoUrl)
        ..initialize().then((_) {
          _videoController.play();
          if (mounted) setState(() {});
        });
      _videoController.addListener(_listener);
    }
  }

  @override
  void dispose() {
    _videoController.removeListener(_listener);
    _videoController.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    if (mounted) {
      setState(() {
        if (_videoController.value.isPlaying) {
          _videoController.pause();
        } else {
          _videoController.play();
        }
      });
    }
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    if (!_videoController.value.isInitialized) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        _togglePlayPause();
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _videoController.value.size.width,
              height: _videoController.value.size.height,
              child: vp.VideoPlayer(_videoController),
            ),
          ),

          if (!_videoController.value.isPlaying)
            Container(
              color: Colors.black26,
              child: const Center(
                child: Icon(Icons.play_arrow, size: 80, color: Colors.white),
              ),
            ),

          Positioned(
            bottom: 40,
            left: 16,
            right: 16,
            child: Column(
              children: [
                vp.VideoProgressIndicator(
                  _videoController,
                  allowScrubbing: true,
                  colors: const vp.VideoProgressColors(
                    playedColor: Colors.red,
                    bufferedColor: Colors.white70,
                    backgroundColor: Colors.white30,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(_videoController.value.position),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    Text(
                      _formatDuration(_videoController.value.duration),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
