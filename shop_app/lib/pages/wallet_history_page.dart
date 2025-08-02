// lib/pages/wallet_history_page.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../models/wallet_transaction_model.dart';
import '../services/api_services.dart';

class WalletHistoryPage extends StatefulWidget {
  const WalletHistoryPage({super.key});

  @override
  State<WalletHistoryPage> createState() => _WalletHistoryPageState();
}

class _WalletHistoryPageState extends State<WalletHistoryPage> {
  final ApiService _apiService = ApiService();
  late Future<List<WalletTransactionModel>> _transactionsFuture;

  @override
  void initState() {
    super.initState();
    _transactionsFuture = _apiService.getWalletTransactions();
  }

  String _formatPrice(String price) {
    final number = double.tryParse(price) ?? 0;
    return NumberFormat('#,###').format(number);
  }

  String _formatDate(DateTime date) {
    return DateFormat('yyyy/MM/dd – kk:mm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('سوابق تراکنش کیف پول'),
          centerTitle: true,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: Image.asset('assets/icons/back.png', width: 24, height: 24),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        body: FutureBuilder<List<WalletTransactionModel>>(
          future: _transactionsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text("خطا: ${snapshot.error}"));
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("هیچ تراکنشی یافت نشد."));
            }

            final transactions = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(12.0),
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final trans = transactions[index];
                final isCredit = trans.transactionType == 'credit';
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: (isCredit ? Colors.green : Colors.red)
                          .withOpacity(0.1),
                      child: Image.asset(
                        isCredit
                            ? 'assets/icons/withdrawal.png'
                            : 'assets/icons/deposit.png',
                        width: 24,
                        height: 24,
                        color: isCredit ? Colors.green : Colors.red,
                      ),
                    ),
                    title: Text(
                      '${trans.transactionTypeDisplay} به مبلغ ${_formatPrice(trans.amount)} تومان',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(_formatDate(trans.createdAt)),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
