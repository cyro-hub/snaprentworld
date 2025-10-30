import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shimmer/shimmer.dart';
import 'package:snaprent/core/constant.dart';
import 'package:snaprent/core/controllers/home_controller.dart';
import 'package:snaprent/core/mock_data.dart';
import 'package:snaprent/core/providers/auth_provider.dart';
import 'package:snaprent/core/services/banner_ads_service.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/screens/tab_screens/home_widget/home_filter_drawer_widget.dart';
import 'package:snaprent/screens/tab_screens/home_widget/home_property_card.dart';
import 'package:snaprent/screens/tab_screens/home_widget/home_profile_drawer_widget.dart';
import 'package:snaprent/screens/tab_screens/home_widget/home_nearby_widget.dart';
import 'package:snaprent/screens/tab_screens/home_widget/nearby_placeholder_widget.dart';
import 'package:snaprent/widgets/search_bar_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late FocusNode _focusNode;
  late ScrollController _scrollController;
  bool _isScrollingDown = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _scrollController = ScrollController()..addListener(_onScroll);
    _focusNode.addListener(() => setState(() {}));

    ref.read(homeControllerProvider.notifier).init();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final notifier = ref.read(homeControllerProvider.notifier);

    if (_scrollController.position.userScrollDirection ==
        ScrollDirection.reverse) {
      if (!_isScrollingDown) {
        setState(() {
          _isScrollingDown = true;
        });
      }
    } else if (_scrollController.position.userScrollDirection ==
        ScrollDirection.forward) {
      if (_isScrollingDown) {
        setState(() {
          _isScrollingDown = false;
        });
      }
    }

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      notifier.loadMoreProperties();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeControllerProvider);
    final notifier = ref.read(homeControllerProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    final userAsyncData = ref.watch(authProvider);

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => showFilterDrawer(context, ref),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 16,
                            color: Colors.indigo,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            state.selectedLocation ?? '${l10n.selectCity}',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.keyboard_arrow_down,
                            size: 28,
                            color: Colors.indigo,
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => showSettingsDrawer(context, ref),
                      child: userAsyncData.when(
                        data: (userState) {
                          final user = userState?.user;
                          if (user != null) {
                            return CircleAvatar(
                              radius: 14,
                              backgroundImage: (user.image?.isNotEmpty == true)
                                  ? NetworkImage(user.image as String)
                                  : const AssetImage(
                                          'assets/test/profile_pic.jpg',
                                        )
                                        as ImageProvider,
                            );
                          }
                          return const Icon(Icons.person, color: Colors.indigo);
                        },
                        loading: () => const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        error: (error, stack) =>
                            const Icon(Icons.person, color: Colors.indigo),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 75,
                    child: CustomSearchBar(
                      hintText: '${l10n.searchProperties}',
                      onChanged: (value) => notifier.setSearchQuery(value),
                      onSubmitted: (value) => notifier.setSearchQuery(value),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 20,
                    child: MenuAnchor(
                      menuChildren: [
                        MenuItemButton(
                          onPressed: () =>
                              notifier.setSelectedPropertyType(null),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.filter_alt,
                                color: Colors.indigo,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.any,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ...propertyTypes.map((type) {
                          return MenuItemButton(
                            onPressed: () {
                              notifier.setSelectedPropertyType(
                                type["name"].toString(),
                              );
                            },
                            child: Row(
                              children: [
                                Icon(type["icon"], color: Colors.indigo),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    getLocalizedPropertyType(
                                      l10n,
                                      type["name"].toString(),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                      builder: (context, controller, child) {
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: IconButton(
                            onPressed: () {
                              if (controller.isOpen) {
                                controller.close();
                              } else {
                                controller.open();
                              }
                            },
                            icon: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  state.selectedPropertyType != null
                                      ? propertyTypes.firstWhere(
                                          (type) =>
                                              type["name"] ==
                                              state.selectedPropertyType,
                                          orElse: () => {
                                            "icon": Icons.filter_alt,
                                          },
                                        )["icon"]
                                      : Icons.filter_alt,
                                  color: Colors.indigo,
                                ),
                                const Icon(
                                  Icons.arrow_drop_down,
                                  color: Colors.indigo,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              Expanded(
                child: RefreshIndicator(
                  onRefresh: notifier.refreshProperties,
                  child: CustomScrollView(
                    controller: _scrollController,
                    slivers: [
                      SliverToBoxAdapter(
                        child:
                            state.stories.isNotEmpty ||
                                (state.isLoading && state.stories.isEmpty)
                            ? NearbySection(
                                stories: state.stories,
                                isLoading:
                                    state.isLoading && state.stories.isEmpty,
                              )
                            : const NearbySectionPlaceholder(),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 12)),
                      SliverToBoxAdapter(
                        child: Text(
                          l10n.recommendedForYou,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo,
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 2)),
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (state.isLoading && state.properties.isEmpty) {
                              return Container(
                                width: double.infinity,
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                child: Shimmer.fromColors(
                                  baseColor: Colors.grey[300]!,
                                  highlightColor: Colors.grey[100]!,
                                  child: Container(
                                    height: 380,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[300],
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              );
                            }

                            if (index != 0 && index % 3 == 0) {
                              final bannerAd = createBannerAd();
                              return Container(
                                width: double.infinity,
                                height: bannerAd.size.height.toDouble(),
                                child: AdWidget(ad: bannerAd),
                              );
                            }

                            if (index < state.properties.length) {
                              final property = state.properties[index];

                              final String imageUrl =
                                  property.images != null &&
                                      property.images!.isNotEmpty
                                  ? property.images!.first
                                  : 'https://placehold.co/600x400/D0D0D0/444444?text=No+Image';

                              return PropertyCard(
                                image: imageUrl,
                                type: property.type.name,
                                propertyId: property.id,
                                rentAmount: property.rentAmount ?? 0,
                                size: property.size ?? 'N/A',
                                title: property.title,
                                currency: property.currency ?? 'KD',
                                paymentFrequency:
                                    property.paymentFrequency ?? 'monthly',
                                description: property.description ?? '',
                                averageRating: property.averageRating ?? 0.0,
                                hasViewed: property.hasViewed ?? false,
                              );
                            } else if (state.isFetchingMore) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                          childCount:
                              state.isLoading && state.properties.isEmpty
                              ? 3
                              : state.properties.length +
                                    (state.isFetchingMore ? 1 : 0),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ],
    );
  }
}
