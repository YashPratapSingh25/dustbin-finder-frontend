
import 'package:dustbin_finder/framework/controller/dustbin_controller.dart';
import 'package:dustbin_finder/framework/controller/user_location_controller.dart';
import 'package:dustbin_finder/ui/home/helper/home_app_bar.dart';
import 'package:dustbin_finder/ui/home/helper/home_listing.dart';
import 'package:dustbin_finder/ui/home/helper/home_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
      // Fetch nearby dustbins from user position
      ref.read(dustbinProvider).fetchNearbyDustbins(ref.read(userLocationProvider).userLatLng);
    },);
  }

  @override
  Widget build(BuildContext context) {
    final userLocationWatch = ref.watch(userLocationProvider);

    ref.listen(
      dustbinProvider, 
      (previous, next) async {
        // If new selected dustbin is actually null
        if (next.selectedDustbinId == null) {
          // If scroll controller has the scroll widget rendered
          if (scrollController.hasClients) {
            await scrollController.animateTo(
              0, 
              duration: const Duration(milliseconds: 300), 
              curve: Curves.easeIn
            );
          }
        }
        // If the selected dustbin is different
        else if (next.selectedDustbinId != next.previouslySelectedDustbinId) {
          // Move the camera focus to that the dustbin with that specific context
          final dustbinListItemKey = next.dustbinKeyMap[next.selectedDustbinId];
          Scrollable.ensureVisible(
            dustbinListItemKey!.currentContext!,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeIn,
            alignment: 0.5
          );
        }  
      },
    );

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
                ? const HomeMap()
                : const Center(child: CircularProgressIndicator()),
          ),

          Expanded(
            child: HomeListing(scrollController: scrollController,),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    scrollController.dispose();
  }
}
