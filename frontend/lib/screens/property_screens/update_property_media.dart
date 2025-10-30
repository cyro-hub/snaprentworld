import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/core/routes_config/go_router.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/add_property_video.dart';
import 'package:snaprent/screens/property_screens/update_property_widgets/update_property_images.dart';

class UpdatePropertyMediaScreen extends ConsumerStatefulWidget {
  final String propertyId;

  const UpdatePropertyMediaScreen({required this.propertyId, super.key});

  @override
  ConsumerState<UpdatePropertyMediaScreen> createState() =>
      _UpdatePropertyMediaScreenState();
}

class _UpdatePropertyMediaScreenState
    extends ConsumerState<UpdatePropertyMediaScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page!.round();
      });
    });

    Future.microtask(() {
      ref
          .read(propertyFormController.notifier)
          .fetchProperty(widget.propertyId);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(propertyFormController);
    final isLoading = ref.watch(propertyFormController).isLoading;

    final router = ref.read(goRouterProvider);

    final l10n = AppLocalizations.of(context)!;

    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (state.property?.title == null) {
      return Scaffold(
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Center(child: Text("${l10n.propertyNotFound}")),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                router.pop();
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 24,
                ),
                backgroundColor: Colors.indigo,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Back', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    UpdatePropertyImagePage(moveToNext: _nextPage),
                    const AddPropertyVideoPage(),
                  ],
                ),
              ),
              _buildPageIndicator(2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageIndicator(int numberOfDots) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(numberOfDots, (index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentPage == index
                      ? Theme.of(context).primaryColor
                      : Colors.grey[300],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
