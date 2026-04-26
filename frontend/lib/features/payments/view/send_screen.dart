import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/account_model.dart';
import '../../../data/repositories/upi_repository.dart';
import '../../../shared/components/app_buttons.dart';
import '../../../shared/components/app_inputs.dart';
import '../../../shared/components/mesh_app_bar.dart';

class SendScreen extends StatefulWidget {
  const SendScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  State<SendScreen> createState() => _SendScreenState();
}

class _SendScreenState extends State<SendScreen> {
  final _receiverController = TextEditingController(text: 'bob@demo');
  final _amountController = TextEditingController(text: '500');
  final _noteController = TextEditingController();
  List<AccountModel> _accounts = [];

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    try {
      final accounts = await context.read<UpiRepository>().loadAccounts();
      if (!mounted) {
        return;
      }
      setState(() => _accounts = accounts);
    } catch (_) {}
  }

  void _continue() {
    final sender = _accounts.isNotEmpty ? _accounts.first.vpa : 'alice@demo';
    final receiver = _receiverController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (receiver.isEmpty || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid receiver and amount')),
      );
      return;
    }
    Navigator.pushNamed(
      context,
      '/confirm',
      arguments: {'receiver': receiver, 'amount': amount, 'sender': sender},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.showAppBar ? const MeshAppBar(title: 'Send Money') : null,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            _accounts.isEmpty
                ? 'Loading sender account...'
                : 'Sender: ${_accounts.first.vpa}',
          ),
          const SizedBox(height: 12),
          AppTextInput(
            controller: _receiverController,
            hint: 'UPI ID or contact',
            prefixIcon: Icons.search_rounded,
          ),
          const SizedBox(height: 12),
          AppTextInput(
            controller: _amountController,
            hint: 'Enter amount',
            keyboardType: TextInputType.number,
            prefixIcon: Icons.currency_rupee_rounded,
          ),
          const SizedBox(height: 12),
          AppTextInput(
            controller: _noteController,
            hint: 'Add note (optional)',
            prefixIcon: Icons.sticky_note_2_outlined,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Continue',
            onPressed: _continue,
          ),
        ],
      ),
    );
  }
}
