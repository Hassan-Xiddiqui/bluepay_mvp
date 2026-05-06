class Wallet {
  const Wallet({
    required this.id,
    required this.userId,
    required this.balance,
    required this.currency,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final double balance;
  final String currency;
  final DateTime updatedAt;

  factory Wallet.fromMap(Map<String, dynamic> map) {
    return Wallet(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      balance: (map['balance'] as num).toDouble(),
      currency: map['currency'] as String,
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
