import 'package:flutter_bloc/flutter_bloc.dart';

import '../database/db_helper.dart';
import '../models/setoran_model.dart';

class SetoranCubit extends Cubit<List<Setoran>> {
  final DbHelper db;

  SetoranCubit(this.db) : super([]);

  Future<void> loadSetoran(String userId) async {
    final data = await db.getSetoran(userId);
    emit(data);
  }

  // Tambah setoran
  Future<void> tambahSetoran(Setoran setoran) async {
    await db.insertSetoran(setoran);

    emit([
      setoran,
      ...state.where((e) => e.id != setoran.id),
    ]);
  }

  // Edit setoran
  Future<void> editSetoran(Setoran setoran) async {
    await db.updateSetoran(setoran);

    emit(
      state.map((e) {
        return e.id == setoran.id ? setoran : e;
      }).toList(),
    );
  }

  // Hapus setoran
  Future<void> hapusSetoran(String id, String userId) async {
    await db.deleteSetoran(id, userId);

    emit(state.where((e) => e.id != id).toList());
  }

  // Undo hapus
  Future<void> undoHapus(String id, String userId) async {
    await db.restoreSetoran(id, userId);
    await loadSetoran(userId);
  }
}
