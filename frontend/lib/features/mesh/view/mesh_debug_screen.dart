import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/upi_repository.dart';
import '../bloc/mesh_bloc.dart';
import '../../../shared/components/device_card.dart';
import '../../../shared/components/mesh_app_bar.dart';

class MeshDebugScreen extends StatefulWidget {
  const MeshDebugScreen({super.key});

  @override
  State<MeshDebugScreen> createState() => _MeshDebugScreenState();
}

class _MeshDebugScreenState extends State<MeshDebugScreen> {
  final List<String> _logs = [];

  @override
  void initState() {
    super.initState();
    context.read<MeshBloc>().add(LoadMeshState());
  }

  Future<void> _inject() async {
    final accounts = await context.read<UpiRepository>().loadAccounts();
    if (!mounted) {
      return;
    }
    if (accounts.length < 2) {
      return;
    }
    context.read<MeshBloc>().add(
      InjectPayment(
        senderVpa: accounts.first.vpa,
        receiverVpa: accounts[1].vpa,
        amount: 100,
        pin: '1234',
      ),
    );
    _logs.insert(0, '[Inject] queued');
  }

  Future<void> _gossip() async => context.read<MeshBloc>().add(RunGossip());
  Future<void> _upload() async => context.read<MeshBloc>().add(FlushBridge());

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MeshBloc, MeshState>(
      listener: (context, state) {
        if (state is MeshError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
          _logs.insert(0, '[Error] ${state.message}');
        } else if (state is MeshSuccess) {
          _logs.insert(0, '[${state.info}] updated');
        }
      },
      builder: (context, state) {
        final isLoading = state is MeshLoading || state is MeshPending;
        final meshState = state is MeshSuccess ? state.meshState : null;
        return Scaffold(
          appBar: const MeshAppBar(title: 'Mesh Debug', showBack: true),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: isLoading && meshState == null
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      Expanded(
                        child: GridView.count(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          children: [
                            for (final device in meshState?.devices ?? [])
                              DeviceCard(
                                name: device.deviceId,
                                status: device.hasInternet ? 'bridge' : 'offline',
                                packets: device.packetCount,
                              ),
                          ],
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          FilledButton(
                            onPressed: isLoading ? null : _inject,
                            child: const Text('Inject'),
                          ),
                          FilledButton(
                            onPressed: isLoading ? null : _gossip,
                            child: const Text('Gossip'),
                          ),
                          OutlinedButton(
                            onPressed: isLoading ? null : _upload,
                            child: const Text('Upload'),
                          ),
                          OutlinedButton(
                            onPressed: () =>
                                context.read<MeshBloc>().add(LoadMeshState()),
                            child: const Text('Refresh'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Logs',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Card(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            _logs.isEmpty ? 'No actions yet' : _logs.take(6).join('\n'),
                            style: const TextStyle(fontFamily: 'monospace'),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
