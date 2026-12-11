import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/setoran_model.dart';
import '../cubit/setoran_cubit.dart';
import '../database/db_helper.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final namaController = TextEditingController();
  final beratController = TextEditingController();

  String jenisSampah = 'Plastik';

  String get userId => Supabase.instance.client.auth.currentUser!.id;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SetoranCubit>().loadSetoran(userId);
    });
  }

  Future<void> showForm({Setoran? data}) async {
    final pageContext = context;

    final currentUser = Supabase.instance.client.auth.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(pageContext).showSnackBar(
        const SnackBar(content: Text('Silakan login terlebih dahulu')),
      );
      return;
    }

    namaController.text = data?.namaPenyetor ?? '';
    beratController.text = data?.beratKg.toString() ?? '';
    jenisSampah = data?.jenisSampah ?? 'Plastik';

    bool isSaving = false;

    await showDialog(
      context: pageContext,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text(data == null ? 'Tambah Setoran' : 'Edit Setoran'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: namaController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Penyetor',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: jenisSampah,
                      decoration: const InputDecoration(
                        labelText: 'Jenis Sampah',
                      ),
                      items: ['Plastik', 'Kertas', 'Organik']
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            jenisSampah = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: beratController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Berat Sampah (kg)',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final nama = namaController.text.trim();

                          final berat = double.tryParse(
                            beratController.text.replaceAll(',', '.'),
                          );

                          if (nama.isEmpty ||
                              berat == null ||
                              !berat.isFinite ||
                              berat <= 0) {
                            ScaffoldMessenger.of(pageContext).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Masukkan nama dan berat yang valid',
                                ),
                              ),
                            );
                            return;
                          }

                          setDialogState(() {
                            isSaving = true;
                          });

                          try {
                            final setoran = Setoran(
                              id: data?.id ?? const Uuid().v4(),
                              userId: currentUser.id,
                              namaPenyetor: nama,
                              jenisSampah: jenisSampah,
                              beratKg: berat,
                              poin: (berat * 1000).round(),
                              createdAt:
                                  data?.createdAt ??
                                  DateTime.now().toIso8601String(),
                              isDeleted: 0,
                              syncStatus: 'pending',
                            );

                            final cubit = pageContext.read<SetoranCubit>();

                            if (data == null) {
                              await cubit.tambahSetoran(setoran);
                            } else {
                              await cubit.editSetoran(setoran);
                            }

                            if (!mounted) return;

                            Navigator.pop(dialogContext);

                            ScaffoldMessenger.of(pageContext).showSnackBar(
                              SnackBar(
                                content: Text(
                                  data == null
                                      ? 'Setoran berhasil ditambahkan'
                                      : 'Setoran berhasil diperbarui',
                                ),
                              ),
                            );
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(pageContext).showSnackBar(
                                SnackBar(content: Text('Gagal menyimpan: $e')),
                              );
                            }
                          } finally {
                            if (dialogContext.mounted) {
                              setDialogState(() {
                                isSaving = false;
                              });
                            }
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> hapus(Setoran data) async {
    await context.read<SetoranCubit>().hapusSetoran(data.id, userId);

    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${data.namaPenyetor} berhasil dihapus'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            context.read<SetoranCubit>().undoHapus(data.id, userId);
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    namaController.dispose();
    beratController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Setoran')),
      body: BlocBuilder<SetoranCubit, List<Setoran>>(
        builder: (context, data) {
          if (data.isEmpty) {
            return const Center(child: Text('Belum ada data setoran'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: data.length,
            itemBuilder: (context, index) {
              final item = data[index];

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(Icons.recycling, color: Colors.green.shade700),
                  ),
                  title: Text(item.namaPenyetor),
                  subtitle: Text(
                    '${item.jenisSampah} • '
                    '${item.beratKg} kg\n'
                    '${item.poin} poin • ${item.syncStatus}',
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        showForm(data: item);
                      } else {
                        hapus(item);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      const PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
