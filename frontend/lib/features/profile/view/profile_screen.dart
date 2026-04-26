import 'package:flutter/material.dart';

import '../../../data/models/account_model.dart';
import '../../../data/services/api_service.dart';
import '../../../shared/components/mesh_app_bar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<List<AccountModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.instance.getAccounts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.showAppBar ? const MeshAppBar(title: 'Profile') : null,
      body: FutureBuilder<List<AccountModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Failed to load accounts: ${snapshot.error}'));
          }
          final accounts = snapshot.data ?? [];
          final current = accounts.isNotEmpty ? accounts.first : null;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(current?.holderName ?? 'User'),
                  subtitle: Text(current?.vpa ?? 'No VPA'),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < accounts.length; i++) ...[
                      ListTile(
                        title: Text(accounts[i].vpa),
                        subtitle: Text(
                          'Balance: Rs ${accounts[i].balance.toStringAsFixed(2)}',
                        ),
                      ),
                      if (i != accounts.length - 1) const Divider(height: 0),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.settings_outlined),
                      title: Text('Settings'),
                    ),
                    Divider(height: 0),
                    ListTile(
                      leading: Icon(Icons.dark_mode_outlined),
                      title: Text('Theme'),
                    ),
                    Divider(height: 0),
                    ListTile(
                      leading: Icon(Icons.security_outlined),
                      title: Text('Security'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Logout'),
              ),
            ],
          );
        },
      ),
    );
  }
}
