
class Setoran {
  final String id;
  final String userId;
  final String namaPenyetor;
  final String jenisSampah;
  final double beratKg;
  final int poin;
  final String createdAt;
  final int isDeleted;
  final String syncStatus;

  Setoran({
    required this.id,
    required this.userId,
    required this.namaPenyetor,
    required this.jenisSampah,
    required this.beratKg,
    required this.poin,
    required this.createdAt,
    this.isDeleted = 0,
    this.syncStatus = 'pending',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'nama_penyetor': namaPenyetor,
      'jenis_sampah': jenisSampah,
      'berat_kg': beratKg,
      'poin': poin,
      'created_at': createdAt,
      'is_deleted': isDeleted,
      'sync_status': syncStatus,
    };
  }

  factory Setoran.fromMap(Map<String, dynamic> map) {
    return Setoran(
      id: map['id'].toString(),
      userId: map['user_id'].toString(),
      namaPenyetor: map['nama_penyetor'].toString(),
      jenisSampah: map['jenis_sampah'].toString(),
      beratKg: (map['berat_kg'] as num).toDouble(),
      poin: (map['poin'] as num).toInt(),
      createdAt: map['created_at'].toString(),
      isDeleted: (map['is_deleted'] as num?)?.toInt() ?? 0,
      syncStatus: map['sync_status']?.toString() ?? 'pending',
    );
  }
}
