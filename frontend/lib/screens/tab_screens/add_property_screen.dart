import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_draft_controller.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/core/models/property/draft_property.dart';
import 'package:snaprent/core/models/property_form_state/property_form_state.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/add_property_1.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/add_property_2.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/add_property_3.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/add_property_4.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/add_property_5.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/add_property_6.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/add_property_7.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/add_property_8.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/add_property_9.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/add_property_10.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/add_property_images.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/add_property_video.dart';

class AddPropertyScreen extends ConsumerStatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  ConsumerState<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends ConsumerState<AddPropertyScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  late List<StepPage> pages;

  @override
  void initState() {
    super.initState();

    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page!.round();
      });
    });

    Future.microtask(() async {
      final draftController = ref.read(propertyDraftProvider.notifier);
      await draftController.fetchDraft();

      final draftState = ref.read(propertyDraftProvider);
      final state = ref.read(propertyFormController);

      _buildPages(state); // Build pages dynamically based on property type

      if (draftState.value != null) {
        final draft = draftState.value!;
        final savedStepName = draft.step;

        // Find page index by saved step
        final savedStepIndex = pages.indexWhere(
          (p) => p.step.name == savedStepName,
        );

        if (savedStepIndex != -1) {
          _pageController.jumpToPage(savedStepIndex);
          setState(() => _currentPage = savedStepIndex);
        }
      } else {
        ref.read(propertyFormController.notifier).resetProperty();
      }
    });
  }

  void _buildPages(PropertyFormState state) {
    pages = [
      StepPage(
        PropertyStep.category,
        PropertyCategoryPage(onNext: _nextPage, onPrevious: _previousPage),
      ),
      StepPage(
        PropertyStep.about,
        PropertyAboutPage(onNext: _nextPage, onPrevious: _previousPage),
      ),
      if (state.property?.type.toLowerCase() != "land")
        StepPage(
          PropertyStep.interior,
          PropertyInteriorDetails(onNext: _nextPage, onPrevious: _previousPage),
        ),
      StepPage(
        PropertyStep.financial,
        PropertyFinancialDetails(onNext: _nextPage, onPrevious: _previousPage),
      ),
      StepPage(
        PropertyStep.location,
        PropertyLocationCoordinatePage(
          onNext: _nextPage,
          onPrevious: _previousPage,
        ),
      ),
      if (state.property?.type.toLowerCase() != "land")
        StepPage(
          PropertyStep.essentials,
          PropertyEssentialsPage(onNext: _nextPage, onPrevious: _previousPage),
        ),
      if (state.property?.type.toLowerCase() != "land")
        StepPage(
          PropertyStep.facilities,
          PropertyFacilitiesPage(onNext: _nextPage, onPrevious: _previousPage),
        ),
      if (state.property?.type.toLowerCase() != "land")
        StepPage(
          PropertyStep.features,
          PropertyFeaturesPage(onNext: _nextPage, onPrevious: _previousPage),
        ),
      if (state.property?.type.toLowerCase() != "land")
        StepPage(
          PropertyStep.rules,
          PropertyHouseRulesPage(onNext: _nextPage, onPrevious: _previousPage),
        ),
      StepPage(
        PropertyStep.contact,
        PropertyContactPage(onNext: _nextPage, onPrevious: _previousPage),
      ),
      StepPage(PropertyStep.images, AddPropertyImagePage(onNext: _nextPage)),
      StepPage(PropertyStep.video, const AddPropertyVideoPage()),
    ];
  }

  void _nextPage() {
    if (_currentPage < pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
      _saveStep();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
      _saveStep();
    }
  }

  void _saveStep() {
    final step = pages[_currentPage].step.name;
    ref.read(propertyDraftProvider.notifier).saveStep(step);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pageWidgets = pages.map((p) => p.page).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: pageWidgets,
              ),
            ),
            _buildPageIndicator(pageWidgets.length),
          ],
        ),
      ),
    );
  }

  Widget _buildPageIndicator(int numberOfDots) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      height: 40,
      child: Row(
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
    );
  }
}
