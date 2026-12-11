import 'package:supabase_flutter/supabase_flutter.dart';
import '../database/db_helper.dart';

class SyncService {
  final supabase = Supabase.instance.client;
  final DbHelper db = DbHelper.instance;

  Future<String> syncData(String userId) async {
    final pending = await db.getPendingSetoran(userId);

    int berhasil = 0;
    int gagal = 0;

    for (final item in pending) {
      try {
        if (item.isDeleted == 1) {
          await supabase
              .from('setoran_sampah')
              .delete()
              .eq('id', item.id)
              .eq('user_id', userId);

          await db.permanentlyDelete(item.id);
        } else {
          await supabase.from('setoran_sampah').upsert({
            'id': item.id,
            'user_id': item.userId,
            'nama_penyetor': item.namaPenyetor,
            'jenis_sampah': item.jenisSampah,
            'berat_kg': item.beratKg,
            'poin': item.poin,
            'created_at': item.createdAt,
          });

          await db.markSynced(item.id);
        }

        berhasil++;
      } catch (e) {
        gagal++;
        print('Gagal sinkronisasi ${item.id}: $e');
      }
    }

    return '$berhasil dari ${pending.length} data berhasil disinkronkan. '
        '$gagal data gagal.';
  }
}
