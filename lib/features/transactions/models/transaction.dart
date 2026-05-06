enum TxType { send, add }

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.senderId,
    this.receiverId,
    required this.amount,
    this.note,
    required this.type,
    required this.status,
    required this.createdAt,
    this.counterpartName,
    required this.isCredit,
  });

  final String id;
  final String senderId;
  final String? receiverId;
  final double amount;
  final String? note;
  final TxType type;
  final String status;
  final DateTime createdAt;
  final String? counterpartName;
  final bool isCredit;

  String get displayTitle {
    if (type == TxType.add) return note ?? 'Top-up';
    return counterpartName ?? (isCredit ? 'Unknown Sender' : 'Unknown Recipient');
  }

  String get displaySubtitle {
    if (type == TxType.add) return 'Wallet top-up';
    return isCredit ? 'Received' : 'Sent';
  }

  static WalletTransaction fromMap(
    Map<String, dynamic> map,
    String currentUserId,
  ) {
    final type = map['type'] == 'add' ? TxType.add : TxType.send;
    final senderId = map['sender_id'] as String;
    final receiverId = map['receiver_id'] as String?;

    final senderData = map['sender'] as Map<String, dynamic>?;
    final receiverData = map['receiver'] as Map<String, dynamic>?;
    final senderName = senderData?['full_name'] as String?;
    final receiverName = receiverData?['full_name'] as String?;

    final bool isCredit;
    final String? counterpartName;

    if (type == TxType.add) {
      isCredit = true;
      counterpartName = null;
    } else {
      isCredit = receiverId == currentUserId;
      counterpartName = isCredit ? senderName : receiverName;
    }

    return WalletTransaction(
      id: map['id'] as String,
      senderId: senderId,
      receiverId: receiverId,
      amount: (map['amount'] as num).toDouble(),
      note: map['note'] as String?,
      type: type,
      status: map['status'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      counterpartName: counterpartName,
      isCredit: isCredit,
    );
  }
}
