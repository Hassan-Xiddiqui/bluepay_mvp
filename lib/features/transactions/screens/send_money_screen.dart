import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/custom_input_field.dart';
import '../../../shared/widgets/loading_button.dart';
import '../../wallet/providers/wallet_provider.dart';
import '../providers/transaction_provider.dart';
import '../repositories/transaction_repository.dart';

class SendMoneyScreen extends ConsumerStatefulWidget {
  const SendMoneyScreen({super.key});

  @override
  ConsumerState<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends ConsumerState<SendMoneyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  bool _verifying = false;
  bool _sending = false;
  String? _recipientName;
  String? _verifiedEmail;
  String? _lookupError;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _verifyRecipient() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _lookupError = 'Enter a valid email first');
      return;
    }
    setState(() {
      _verifying = true;
      _lookupError = null;
      _recipientName = null;
      _verifiedEmail = null;
    });
    try {
      final name = await ref
          .read(transactionRepositoryProvider)
          .lookupUserByEmail(email);
      if (!mounted) return;
      setState(() {
        _recipientName = name;
        _verifiedEmail = name == null ? null : email;
        _lookupError =
            name == null ? 'No BluePay user found with that email' : null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _lookupError = 'Could not look up recipient');
    } finally {
      if (!mounted) return;
      setState(() => _verifying = false);
    }
  }

  Future<void> _send() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_recipientName == null || _verifiedEmail != _emailCtrl.text.trim()) {
      _showError('Please verify the recipient first');
      return;
    }

    final amount = double.tryParse(_amountCtrl.text.replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      _showError('Enter a valid amount');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Confirm Transfer'),
        content: Text(
          'Send PKR ${_amountCtrl.text} to $_recipientName?',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Send')),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _sending = true);
    try {
      await ref.read(transactionRepositoryProvider).transferMoney(
            receiverEmail: _emailCtrl.text.trim(),
            amount: amount,
            note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
          );

      // Refresh wallet balance and transaction list.
      ref.invalidate(walletProvider);
      ref.read(transactionListProvider.notifier).load();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'PKR ${_amountCtrl.text} sent to $_recipientName successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      }
    } catch (e) {
      _showError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.danger),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Send Money')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          children: [
            // Safety banner
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Row(
                children: [
                  Icon(Icons.shield_rounded, color: Colors.white),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Transfers are instant and irreversible. Double-check the recipient.',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Recipient email + verify
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CustomInputField(
                    controller: _emailCtrl,
                    label: 'Recipient Email',
                    hint: 'recipient@example.com',
                    icon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    onEditingComplete: _verifyRecipient,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Enter recipient email' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        backgroundColor: AppColors.navy,
                      ),
                      onPressed: _verifying ? null : _verifyRecipient,
                      child: _verifying
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Verify'),
                    ),
                  ),
                ),
              ],
            ),

            // Recipient status
            if (_recipientName != null) ...[
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF9F3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded,
                        color: AppColors.success, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      _recipientName!,
                      style: const TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (_lookupError != null) ...[
              const SizedBox(height: 8),
              Text(
                _lookupError!,
                style: const TextStyle(color: AppColors.danger, fontSize: 13),
              ),
            ],

            const SizedBox(height: 20),
            CustomInputField(
              controller: _amountCtrl,
              label: 'Amount (PKR)',
              hint: '5,000',
              icon: Icons.payments_outlined,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter an amount';
                if (double.tryParse(v) == null) return 'Enter a valid number';
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomInputField(
              controller: _noteCtrl,
              label: 'Note (optional)',
              hint: 'Rent, dinner, groceries...',
              icon: Icons.note_alt_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: 28),
            LoadingButton(
              onPressed: _send,
              label: 'Send Money',
              loading: _sending,
              icon: Icons.send_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
