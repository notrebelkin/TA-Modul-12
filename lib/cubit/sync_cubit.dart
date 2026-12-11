import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../services/sync_service.dart';

class SyncCubit extends Cubit<String> {
  final SyncService service;

  StreamSubscription<List<ConnectivityResult>>? subscription;

  bool isSyncing = false;

  SyncCubit(this.service) : super('Siap');

  void monitorConnection(String userId) {
    subscription?.cancel();

    subscription = Connectivity()
        .onConnectivityChanged
        .listen((results) async {
      final online = results.any(
        (result) => result != ConnectivityResult.none,
      );

      if (online) {
        await sync(userId);
      } else {
        emit('Offline');
      }
    });
  }

  Future<void> sync(String userId) async {
    if (isSyncing) return;

    isSyncing = true;
    emit('Menyinkronkan...');

    try {
      final result = await service.syncData(userId);
      emit(result);
    } catch (e) {
      emit('Sinkronisasi gagal: $e');
    } finally {
      isSyncing = false;
    }
  }

  @override
  Future<void> close() async {
    await subscription?.cancel();
    return super.close();
  }
}
