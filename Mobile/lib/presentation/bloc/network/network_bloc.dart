import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:trove/core/services/connectivity_service.dart';

part 'network_event.dart';
part 'network_state.dart';

class NetworkBloc extends Bloc<NetworkEvent, NetworkState> {
  final ConnectivityService _connectivityService;
  late StreamSubscription<bool> _subscription;

  NetworkBloc(this._connectivityService) : super(NetworkInitial()) {
    on<NetworkObserve>(_onObserve);
    on<NetworkNotify>(_onNotify);
  }

  void _onObserve(NetworkObserve event, Emitter<NetworkState> emit) async {
    // Check initial state
    final isConnected = await _connectivityService.checkInitialConnection();
    if (isConnected) {
      emit(NetworkSuccess());
    } else {
      emit(NetworkFailure());
    }

    // Listen to changes
    _subscription = _connectivityService.connectionStatus.listen((isConnected) {
      add(NetworkNotify(isConnected: isConnected));
    });
  }

  void _onNotify(NetworkNotify event, Emitter<NetworkState> emit) {
    if (event.isConnected) {
      emit(NetworkSuccess());
    } else {
      emit(NetworkFailure());
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
