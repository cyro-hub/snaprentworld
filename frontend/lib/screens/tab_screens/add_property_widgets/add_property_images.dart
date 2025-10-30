import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/core/providers/snackbar_provider.dart';
import 'package:snaprent/l10n/app_localizations.dart';

class AddPropertyImagePage extends ConsumerStatefulWidget {
  final VoidCallback moveToNext;

  const AddPropertyImagePage({required this.moveToNext, super.key});

  @override
  ConsumerState<AddPropertyImagePage> createState() =>
      _AddPropertyImagePageState();
}

class _AddPropertyImagePageState extends ConsumerState<AddPropertyImagePage> {
  List<String> _images = [];
  final int maxImages = 8;

  Future<void> _pickImages(AppLocalizations l10n) async {
    final ImagePicker picker = ImagePicker();
    final List<XFile>? pickedFiles = await picker.pickMultiImage();

    if (pickedFiles != null && pickedFiles.isNotEmpty) {
      final List<String> validImages = [];

      for (var pickedFile in pickedFiles) {
        final imageFile = File(pickedFile.path);

        // Prevent duplicate
        if (_images.contains(imageFile.path)) {
          ref
              .read(snackbarNotifierProvider.notifier)
              .show(
                '${l10n.thisImageHasAlreadyBeenAdded}',
                type: SnackbarType.error,
              );
          continue;
        }

        try {
          final image = await decodeImageFromList(imageFile.readAsBytesSync());
          final int width = image.width;
          final int height = image.height;

          validImages.add(imageFile.path);

          // Portrait check
          // if (height > width) {
          //   final double aspectRatio = width / height;
          //   if (aspectRatio >= 0.2 && aspectRatio <= 0.9) {
          //     validImages.add(imageFile.path);
          //   } else {
          //     ref
          //         .read(snackbarNotifierProvider.notifier)
          //         .show(
          //           '${l10n.pleaseSelectAPortraitImageSimilarToMobileScreenRatio}',
          //           type: SnackbarType.error,
          //         );
          //   }
          // } else {
          //   ref
          //       .read(snackbarNotifierProvider.notifier)
          //       .show(
          //         '${l10n.pleaseSelectAPortraitImageTallerThanWide}',
          //         type: SnackbarType.error,
          //       );
          // }
        } catch (e) {
          ref
              .read(snackbarNotifierProvider.notifier)
              .show(
                '${l10n.failedToLoadImagePleaseTryAnotherFile}',
                type: SnackbarType.error,
              );
        }
      }

      setState(() {
        final availableSlots = maxImages - _images.length;
        _images.addAll(validImages.take(availableSlots));
      });

      if (validImages.isNotEmpty) {
        // ref
        //     .read(snackbarNotifierProvider.notifier)
        //     .show('Images added successfully.', type: SnackbarType.success);
      }
    }
  }

  void _removeImage(int index, AppLocalizations l10n) {
    setState(() {
      _images.removeAt(index);
    });
    ref
        .read(snackbarNotifierProvider.notifier)
        .show('${l10n.imageRemoved}', type: SnackbarType.warning);
  }

  Widget _buildDottedAddButton() {
    return AspectRatio(
      aspectRatio: 1, // square shape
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

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(propertyFormController).isLoading;

    final notifier = ref.read(propertyFormController.notifier);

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
                    "${l10n.addPropertyImagesMax6}",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                  const SizedBox(height: 20),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 9 / 16, // Ensure portrait layout
                        ),
                    itemCount: _images.length < maxImages
                        ? _images.length + 1
                        : maxImages,
                    itemBuilder: (context, index) {
                      if (index < _images.length) {
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                File(_images[index]),
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 5,
                              right: 5,
                              child: GestureDetector(
                                onTap: () => _removeImage(index, l10n),
                                child: const CircleAvatar(
                                  radius: 12,
                                  backgroundColor: Colors.red,
                                  child: Icon(
                                    Icons.close,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      } else {
                        return GestureDetector(
                          onTap: () {
                            _pickImages(l10n);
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
                    FocusScope.of(context).unfocus();
                    if (_images.isEmpty) {
                      widget.moveToNext();
                    } else {
                      await notifier.onSubmitFiles(_images);
                      if (mounted) {
                        widget.moveToNext();
                      }
                    }
                  },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              backgroundColor: _images.isEmpty ? Colors.white : Colors.indigo,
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
                    _images.isEmpty ? "${l10n.skip}" : "${l10n.upload}",
                    style: TextStyle(
                      color: _images.isEmpty ? Colors.indigo : Colors.white,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
