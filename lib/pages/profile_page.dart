import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../cubit/theme_cubit.dart';
import '../cubit/sync_cubit.dart';
import 'auth_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Pengelola'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),

          const CircleAvatar(
            radius: 45,
            child: Icon(Icons.person, size: 50),
          ),

          const SizedBox(height: 15),

          Center(
            child: Text(
              user.email ?? 'Pengelola',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const Center(
            child: Text('Bank Sampah RW 05'),
          ),

          const SizedBox(height: 30),

          const Text(
            'Pengaturan Aplikasi',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            child: BlocBuilder<ThemeCubit, bool>(
              builder: (context, isDark) {
                return SwitchListTile(
                  secondary: const Icon(Icons.dark_mode),
                  title: const Text('Mode Gelap'),
                  subtitle: const Text(
                    'Mengubah tampilan aplikasi',
                  ),
                  value: isDark,
                  onChanged: (value) {
                    context.read<ThemeCubit>().toggleTheme(value);
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Sinkronisasi Data',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),

          Card(
            child: BlocBuilder<SyncCubit, String>(
              builder: (context, status) {
                return ListTile(
                  leading: const Icon(
                    Icons.cloud_sync,
                    color: Colors.green,
                  ),
                  title: const Text('Status Sinkronisasi'),
                  subtitle: Text(status),
                  trailing: IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () {
                      context.read<SyncCubit>().sync(user.id);
                    },
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 25),

          ElevatedButton.icon(
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();

              if (!context.mounted) return;

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const AuthPage(),
                ),
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(14),
            ),
          ),
        ],
      ),
    );
  }
}
