
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../cubit/setoran_cubit.dart';
import '../cubit/sync_cubit.dart';
import '../database/db_helper.dart';
import 'notes_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  String get userId =>
      Supabase.instance.client.auth.currentUser!.id;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SetoranCubit>().loadSetoran(userId);
      context.read<SyncCubit>().monitorConnection(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const DashboardPage(),
      const NotesPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: Colors.green.shade700,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Setoran',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser!;
    final db = DbHelper.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bank Sampah Digital'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<SetoranCubit>().loadSetoran(user.id);
            },
          ),
        ],
      ),
      body: FutureBuilder(
        future: Future.wait([
          db.getSetoran(user.id),
          db.getTotalPending(user.id),
          db.getTotalBerat(user.id),
        ]),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final setoran = snapshot.data![0] as List;
          final pending = snapshot.data![1] as int;
          final berat = snapshot.data![2] as double;

          return RefreshIndicator(
            onRefresh: () async {
              context.read<SetoranCubit>().loadSetoran(user.id);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Halo, Pengelola!',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 5),
                const Text('Selamat datang di Bank Sampah Digital.'),
                const SizedBox(height: 20),

                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.4,
                  children: [
                    _statCard(
                      'Total Setoran',
                      '${setoran.length}',
                      Icons.receipt_long,
                      Colors.green,
                    ),
                    _statCard(
                      'Pending Sync',
                      '$pending',
                      Icons.cloud_upload,
                      Colors.orange,
                    ),
                    _statCard(
                      'Total Berat',
                      '${berat.toStringAsFixed(1)} kg',
                      Icons.scale,
                      Colors.blue,
                    ),
                    _statCard(
                      'Total Poin',
                      '${setoran.fold<int>(
                        0,
                        (sum, item) => sum + item.poin as int,
                      )}',
                      Icons.stars,
                      Colors.amber,
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                const Text(
                  'Setoran Terbaru',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                if (setoran.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('Belum ada setoran'),
                    ),
                  )
                else
                  ...setoran.take(5).map((item) {
                    return Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.recycling,
                          color: Colors.green,
                        ),
                        title: Text(item.namaPenyetor),
                        subtitle: Text(item.jenisSampah),
                        trailing: Text('${item.beratKg} kg'),
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
