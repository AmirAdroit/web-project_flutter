// lib/models/wallet_transaction_model.dart

class WalletTransactionModel {
  final int id;
  final String amount;
  final String transactionType; // 'credit' or 'debit'
  final String transactionTypeDisplay; // 'واریز' or 'برداشت'
  final DateTime createdAt;

  WalletTransactionModel({
    required this.id,
    required this.amount,
    required this.transactionType,
    required this.transactionTypeDisplay,
    required this.createdAt,
  });

  factory WalletTransactionModel.fromJson(Map<String, dynamic> json) {
    return WalletTransactionModel(
      id: json['id'],
      amount: json['amount'],
      transactionType: json['transaction_type'],
      transactionTypeDisplay: json['transaction_type_display'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
