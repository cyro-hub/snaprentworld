import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/about_property.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/add_property_images.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/add_property_video.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/area_description_property.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/property_contact.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/property_country_details.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/property_details.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/property_interior_1.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/property_interior_2.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/property_location_coordinate.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/property_price.dart';
import 'package:snaprent/screens/tab_screens/add_property_widgets/property_rules.dart';

class AddPropertyScreen extends ConsumerStatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  ConsumerState<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends ConsumerState<AddPropertyScreen> {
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
      ref.read(propertyFormController.notifier).init();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 11) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(propertyFormController);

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
                    AboutPropertyPage(onNext: _nextPage),
                    PropertyDetailsPage(
                      onNext: _nextPage,
                      onPrevious: _previousPage,
                    ),
                    PropertyPricePage(
                      onNext: _nextPage,
                      onPrevious: _previousPage,
                    ),
                    PropertyCountryDetailsPage(
                      onNext: _nextPage,
                      onPrevious: _previousPage,
                    ),
                    PropertyAreaDescriptionPage(
                      onNext: _nextPage,
                      onPrevious: _previousPage,
                    ),
                    PropertyLocationCoordinatePage(
                      onNext: _nextPage,
                      onPrevious: _previousPage,
                    ),
                    if (state.property?.type != "land")
                      PropertyInterior1Page(
                        onNext: _nextPage,
                        onPrevious: _previousPage,
                      ),
                    if (state.property?.type != "land")
                      PropertyInterior2Page(
                        onNext: _nextPage,
                        onPrevious: _previousPage,
                      ),
                    if (state.property?.type != "land")
                      PropertyRulesPage(
                        onNext: _nextPage,
                        onPrevious: _previousPage,
                      ),
                    PropertyContactPage(
                      onPrevious: _previousPage,
                      onNext: _nextPage,
                    ),
                    AddPropertyImagePage(moveToNext: _nextPage),
                    const AddPropertyVideoPage(),
                  ],
                ),
              ),
              _buildPageIndicator(state.property?.type != "land" ? 12 : 9),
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
