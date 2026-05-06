import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../features/transactions/models/transaction.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.showStatus = false,
  });

  final WalletTransaction transaction;
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final amountColor =
        transaction.isCredit ? AppColors.success : AppColors.danger;
    final amountPrefix = transaction.isCredit ? '+' : '-';
    final formattedAmount =
        NumberFormat('#,##0.##', 'en_US').format(transaction.amount);

    final dateStr = DateFormat('MMM d, yyyy').format(transaction.createdAt);
    final timeStr = DateFormat('hh:mm a').format(transaction.createdAt);
    final subtitle = showStatus
        ? '$dateStr - $timeStr - ${transaction.status}'
        : dateStr;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 23,
            backgroundColor: transaction.isCredit
                ? const Color(0xFFEAF9F3)
                : AppColors.primaryLight,
            child: Icon(
              transaction.type == TxType.add
                  ? Icons.add_rounded
                  : transaction.isCredit
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded,
              color: transaction.isCredit ? AppColors.success : AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$amountPrefix PKR $formattedAmount',
            style: TextStyle(
              color: amountColor,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
