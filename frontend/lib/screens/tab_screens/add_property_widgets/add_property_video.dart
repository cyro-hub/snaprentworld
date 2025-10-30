import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/core/providers/snackbar_provider.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:video_player/video_player.dart';

class AddPropertyVideoPage extends ConsumerStatefulWidget {
  const AddPropertyVideoPage({super.key});

  @override
  ConsumerState<AddPropertyVideoPage> createState() =>
      _AddPropertyVideoPageState();
}

class _AddPropertyVideoPageState extends ConsumerState<AddPropertyVideoPage> {
  final int maxVideos = 2;
  static const int maxVideoSizeInBytes = 12 * 1024 * 1024;
  List<File> _videos = [];
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickVideo(AppLocalizations l10n) async {
    if (_videos.length >= maxVideos) return;

    final XFile? pickedFile = await _picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 3),
    );

    if (pickedFile != null) {
      final File videoFile = File(pickedFile.path);

      final VideoPlayerController tempController = VideoPlayerController.file(
        videoFile,
      );

      try {
        await tempController.initialize();
        final double aspectRatio = tempController.value.aspectRatio;
        tempController.dispose();

        if (aspectRatio < 0.1 || aspectRatio > 0.9) {
          ref
              .read(snackbarNotifierProvider.notifier)
              .show(
                '${l10n.pleaseSelectAPortraitVideoWithARatioSimilarToAMobileScreen}',
                type: SnackbarType.error,
              );
          return;
        }

        final int sizeInBytes = await videoFile.length();
        if (sizeInBytes > maxVideoSizeInBytes) {
          ref
              .read(snackbarNotifierProvider.notifier)
              .show(
                '${l10n.theSelectedVideoIsTooLarge4MB}',
                type: SnackbarType.error,
              );
          return;
        }

        if (_videos.any((video) => video.path == videoFile.path)) {
          ref
              .read(snackbarNotifierProvider.notifier)
              .show(
                '${l10n.thisVideoHasAlreadyBeenAdded}',
                type: SnackbarType.error,
              );
          return;
        }

        setState(() {
          _videos.add(videoFile);
        });
        ref
            .read(snackbarNotifierProvider.notifier)
            .show('${l10n.videoAddedSuccessfully}', type: SnackbarType.success);
      } catch (e) {
        tempController.dispose();
        ref
            .read(snackbarNotifierProvider.notifier)
            .show(
              '${l10n.failedToLoadVideoPleaseTryAnotherFile}',
              type: SnackbarType.error,
            );
      }
    }
  }

  void _removeVideo(int index, AppLocalizations l10n) {
    setState(() {
      _videos.removeAt(index);
    });
    ref
        .read(snackbarNotifierProvider.notifier)
        .show('${l10n.videoRemoved}', type: SnackbarType.warning);
  }

  Widget _buildDottedAddButton() {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: DottedBorder(
        options: const RoundedRectDottedBorderOptions(
          dashPattern: [6, 4],
          strokeWidth: 2,
          radius: Radius.circular(12),
          color: Colors.grey,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: Icon(
              Icons.add_a_photo_outlined,
              size: 40,
              color: Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVideoPreview(File videoFile, int index, AppLocalizations l10n) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          _VideoPlayerWidget(file: videoFile),
          Positioned(
            top: 5,
            right: 5,
            child: GestureDetector(
              onTap: () => _removeVideo(index, l10n),
              child: const CircleAvatar(
                radius: 12,
                backgroundColor: Colors.red,
                child: Icon(Icons.close, size: 16, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(propertyFormController);
    final isLoading = ref.watch(propertyFormController).isLoading;

    final notifier = ref.read(propertyFormController.notifier);

    final hasImages = state.property?.images?.isNotEmpty ?? false;

    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Text(
                    "${l10n.addPropertyVideos1MinMax}",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                  const SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 9 / 16,
                        ),
                    itemCount: _videos.length < maxVideos
                        ? _videos.length + 1
                        : maxVideos,
                    itemBuilder: (context, index) {
                      if (index < _videos.length) {
                        return _buildVideoPreview(_videos[index], index, l10n);
                      } else {
                        return GestureDetector(
                          onTap: () {
                            _pickVideo(l10n);
                          },
                          child: _buildDottedAddButton(),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: isLoading
                ? null
                : () async {
                    final hasVideos = _videos.isNotEmpty;
                    FocusScope.of(context).unfocus();

                    if (hasImages && !hasVideos) {
                      if (mounted) {
                        notifier.resetProperty();
                        context.pop();
                      }
                    } else {
                      await notifier.onSubmitFiles(_videos);
                    }
                  },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              backgroundColor: (hasImages && _videos.isEmpty)
                  ? Colors.white
                  : Colors.indigo,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    (hasImages && _videos.isEmpty)
                        ? '${l10n.skip}'
                        : '${l10n.upload}',
                    style: TextStyle(
                      color: (hasImages && _videos.isEmpty)
                          ? Colors.indigo
                          : Colors.white,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _VideoPlayerWidget extends StatefulWidget {
  final File file;
  const _VideoPlayerWidget({required this.file});

  @override
  State<_VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<_VideoPlayerWidget> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(widget.file)
      ..initialize().then((_) {
        setState(() {});
      });
    _controller.setLooping(true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _controller.value.isInitialized
        ? GestureDetector(
            onTap: () {
              if (_controller.value.isPlaying) {
                _controller.pause();
              } else {
                _controller.play();
              }
              setState(() {});
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                VideoPlayer(_controller),
                if (!_controller.value.isPlaying)
                  const Icon(
                    Icons.play_circle_fill,
                    size: 50,
                    color: Colors.white70,
                  ),
              ],
            ),
          )
        : const Center(child: CircularProgressIndicator());
  }
}
