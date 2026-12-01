
import 'package:dustbin_finder/framework/controller/dustbin_controller.dart';
import 'package:dustbin_finder/framework/controller/user_location_controller.dart';
import 'package:dustbin_finder/ui/home/helper/home_app_bar.dart';
import 'package:dustbin_finder/ui/home/helper/home_listing.dart';
import 'package:dustbin_finder/ui/home/helper/home_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  Widget build(BuildContext context) {
    final dustbinListingWatch = ref.watch(dustbinProvider);
    final userLocationWatch = ref.watch(userLocationProvider);

    final dustbins = dustbinListingWatch.fetchDustbinsState.success?.result;

    return Scaffold(
      appBar: HomeAppBar(
        userAddress: userLocationWatch.userAddress ?? "-",
        userName: "Yash",
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Map View
          SizedBox(
            height: MediaQuery.heightOf(context) * 0.4,
            child: userLocationWatch.userLatLng != null
                ? HomeMap(
                    userLocation: userLocationWatch.userLatLng!,
                    dustbins: dustbins ?? [],
                  )
                : const Center(child: CircularProgressIndicator()),
          ),

          Expanded(
            child: HomeListing(
              isLoading: dustbinListingWatch.fetchDustbinsState.isLoading,
              errorMessage:
                  dustbinListingWatch.fetchDustbinsState.errorMessage,
              dustbins: dustbins ?? [],
              onRetry: () {
                ref.read(dustbinProvider).fetchNearbyDustbins(userLocationWatch.userLatLng);
              },
            ),
          ),
        ],
      ),
    );
  }

  
}
