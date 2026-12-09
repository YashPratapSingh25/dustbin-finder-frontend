import 'package:dustbin_finder/framework/core/di/injection.dart';
import 'package:dustbin_finder/framework/repository/dustbin/contract/dustbin_repository.dart';
import 'package:dustbin_finder/framework/repository/dustbin/model/dustbin_model.dart';
import 'package:dustbin_finder/framework/repository/dustbin/model/request/nearby_dustbins_request_model.dart';
import 'package:dustbin_finder/framework/repository/dustbin/model/response/nearby_dustbin_response_model.dart';
import 'package:dustbin_finder/framework/utils/ui_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';

final dustbinProvider = ChangeNotifierProvider<DustbinController>(
  (ref) => getIt<DustbinController>(),
);

@injectable
class DustbinController extends ChangeNotifier {
  DustbinController(this.dustbinRepository);
  final DustbinRepository dustbinRepository;

  String? selectedDustbinId;
  String? previouslySelectedDustbinId;

  void updateSelectedDustbin(String? newDustbinId) {
    previouslySelectedDustbinId = selectedDustbinId;
    selectedDustbinId = newDustbinId;
    notifyListeners();
  }

  Dustbin? get selectedDustbin => selectedDustbinId == null ?
    null :
    fetchDustbinsState.success?.result.firstWhere((element) => element.id == selectedDustbinId,);

  // Maintains a map to store dustbin id and its global key which is assigned to list elements
  // so that we can find the selected dustbin in the list when tapped on the specific dustbin map marker
  Map <String, GlobalKey> dustbinKeyMap = {};

  final fetchDustbinsState = UiState<NearbyDustbinsResponseModel>();

  void updateDustbinKeyMap (List<Dustbin> dustbins) {
    for (final dustbin in dustbins) {
      // Add the dustbin id and a new global key if a key doesn't exist
      dustbinKeyMap.putIfAbsent(dustbin.id, () => GlobalKey(),);
    }
  }

  Future<void> fetchNearbyDustbins(Position? position) async {
    if (position == null) return;

    fetchDustbinsState
      ..isLoading = true
      ..errorMessage = null
      ..success = null;

    notifyListeners();

    try {
      final nearbyResponse = await dustbinRepository.fetchNearbyDustbins(
          NearbyDustbinsRequestModel(
              latitude: position.latitude,
              longitude: position.longitude));

      nearbyResponse.when(
        success: (data) {
          fetchDustbinsState.success = data;
          // Add the dustbins in the map
          updateDustbinKeyMap(fetchDustbinsState.success!.result);
        },
        failure: (error) {
          fetchDustbinsState.errorMessage = error.message;
        },
      );
    } catch (error) {
      fetchDustbinsState.errorMessage = error.toString();
    } finally {
      fetchDustbinsState.isLoading = false;
      notifyListeners();
    }
  }
}
