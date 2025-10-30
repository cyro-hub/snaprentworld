import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:snaprent/core/controllers/favourite_controller.dart';
import 'package:snaprent/core/routes_config/go_router.dart';
import 'package:snaprent/l10n/app_localizations.dart';

class FavouriteScreen extends ConsumerStatefulWidget {
  const FavouriteScreen({super.key});

  @override
  ConsumerState<FavouriteScreen> createState() => _FavouriteScreenState();
}

class _FavouriteScreenState extends ConsumerState<FavouriteScreen>
    with RouteAware {
  @override
  initState() {
    super.initState();
    Future.microtask(() {
      ref.read(favouriteControllerProvider.notifier).loadFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(favouriteControllerProvider);
    final notifier = ref.read(favouriteControllerProvider.notifier);
    final router = ref.watch(goRouterProvider);

    final l10n = AppLocalizations.of(context)!;

    return Stack(
      children: [
        Positioned.fill(
          child: state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: notifier.loadFavorites,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(0, 16, 0, 120),
                    child: state.favouriteProperties.isEmpty
                        ? SizedBox(
                            height:
                                MediaQuery.of(context).size.height -
                                (kToolbarHeight + kBottomNavigationBarHeight),
                            child: Center(
                              child: Text(
                                "${l10n.noFavouriteYet} 🤔",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          )
                        : Column(
                            children: state.favouriteProperties.map((property) {
                              final image =
                                  property["image"] ??
                                  "https://via.placeholder.com/150";
                              final title = property["title"] ?? "";
                              final city = property["city"] ?? "";
                              final propertyId = property["_id"];

                              return Padding(
                                padding: const EdgeInsets.all(0),
                                child: Dismissible(
                                  key: ValueKey(propertyId),
                                  direction: DismissDirection.startToEnd,
                                  background: Container(
                                    color: Colors.orange,
                                    alignment: Alignment.centerLeft,
                                    padding: const EdgeInsets.only(left: 20),
                                    child: const Icon(
                                      Icons.delete,
                                      color: Colors.white,
                                    ),
                                  ),
                                  onDismissed: (direction) {
                                    if (direction ==
                                        DismissDirection.startToEnd) {
                                      notifier.toggleFavorite(propertyId);
                                    }
                                  },
                                  child: GestureDetector(
                                    onTap: () {
                                      router.push('/property/$propertyId');
                                    },
                                    child: Card(
                                      elevation: 2,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: ListTile(
                                        leading: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: CachedNetworkImage(
                                            imageUrl: image,
                                            width: 60,
                                            height: 60,
                                            fit: BoxFit.cover,
                                            placeholder: (context, url) =>
                                                const CircularProgressIndicator(),
                                            errorWidget:
                                                (context, url, error) =>
                                                    const Icon(Icons.error),
                                          ),
                                        ),
                                        title: Text(title),
                                        subtitle: Text(city),
                                        trailing: const Icon(
                                          Icons.arrow_forward_ios,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                ),
        ),
      ],
    );
  }
}
