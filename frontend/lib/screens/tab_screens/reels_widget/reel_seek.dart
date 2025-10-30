import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

Widget seekBar(VideoPlayerController controller) => Directionality(
  textDirection: TextDirection.ltr,
  child: Positioned(
    bottom: 36,
    left: -16,
    right: -16,
    child: ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, child) {
        final pos = value.position.inMilliseconds.toDouble();
        final dur = value.duration.inMilliseconds.toDouble();
        return Column(
          children: [
            Slider(
              value: pos.clamp(0, dur),
              min: 0,
              max: dur > 0 ? dur : 1,
              activeColor: Colors.indigo,
              inactiveColor: Colors.white70,
              onChanged: (newValue) {
                controller.seekTo(Duration(milliseconds: newValue.toInt()));
              },
            ),
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //   children: [
            //     Text(
            //       _fmt(value.position),
            //       style: const TextStyle(color: Colors.white),
            //     ),
            //     Text(
            //       _fmt(value.duration),
            //       style: const TextStyle(color: Colors.white),
            //     ),
            //   ],
            // ),
          ],
        );
      },
    ),
  ),
);

  // String _fmt(Duration d) {
  //   final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  //   final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  //   return "$m:$s";
  // }