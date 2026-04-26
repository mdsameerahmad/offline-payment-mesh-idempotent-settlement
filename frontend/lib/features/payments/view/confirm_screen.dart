import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/payment_bloc.dart';
import '../../../shared/components/app_buttons.dart';
import '../../../shared/components/app_cards.dart';
import '../../../shared/components/app_chips.dart';
import '../../../shared/components/app_inputs.dart';
import '../../../shared/components/mesh_app_bar.dart';

class ConfirmScreen extends StatefulWidget {
  const ConfirmScreen({super.key});

  @override
  State<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends State<ConfirmScreen> {
  @override
  Widget build(BuildContext context) {
    final args = (ModalRoute.of(context)?.settings.arguments ?? {})
        as Map<dynamic, dynamic>;
    final sender = args['sender'] as String? ?? 'alice@demo';
    final receiver = args['receiver'] as String? ?? 'receiver@demo';
    final amount = (args['amount'] as num?)?.toDouble() ?? 0;

    return BlocConsumer<PaymentBloc, PaymentState>(
      listener: (context, state) {
        if (state is PaymentError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        } else if (state is PaymentSuccess) {
          Navigator.pushNamed(
            context,
            '/processing',
            arguments: {
              'flush': {
                'uploadsAttempted': state.uploadsAttempted,
                'results': [
                  {'outcome': state.outcome}
                ],
              },
            },
          );
        }
      },
      builder: (context, state) {
        final bool loading = state is PaymentLoading || state is PaymentPending;
        return Scaffold(
          appBar: const MeshAppBar(title: 'Confirm Payment', showBack: true),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ReceiverCard(name: receiver, upiId: receiver),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  title: Text(
                    'Rs ${amount.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 22),
                  ),
                  subtitle: const Text('You are sending via UPI Mesh'),
                ),
              ),
              const SizedBox(height: 8),
              StatusChip(
                label: state is PaymentPending ? 'Pending (offline)' : 'Offline Mesh',
                type: StatusChipType.pending,
              ),
              const SizedBox(height: 12),
              const Text(
                'This transaction settles when any node regains internet.',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 16),
              const PinInput(),
              const SizedBox(height: 24),
              PrimaryButton(
                label: loading ? 'Processing...' : 'Pay',
                onPressed: loading
                    ? null
                    : () {
                        context.read<PaymentBloc>().add(
                              SendPayment(
                                sender: sender,
                                recipient: receiver,
                                amount: amount,
                                pin: '1234',
                              ),
                            );
                      },
                icon: Icons.lock_open_rounded,
              ),
            ],
          ),
        );
      },
    );
  }
}
