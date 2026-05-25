import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../components/item_transaction.dart';
import '../models/model_transaction.dart';
import '../states/local_sum_provider.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});
  @override
  State<StatefulWidget> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {

  // ─── Акцентные цвета (одинаковы в обеих темах) ───────────────────────────
  static const Color _purple2 = Color(0xFF7C4DCC);
  static const Color _purple1 = Color(0xFFAB7FF0);
  static const Color _green   = Color(0xFF4CAF50);
  static const Color _red     = Color(0xFFE53935);

  // ─── Тема-зависимые цвета ────────────────────────────────────────────────
  Color _purpleLight(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF1E1333)
          : const Color(0xFFF3EEFF);

  Color _cardBg(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF2A1F45)
          : const Color(0xFFFFFFFF);

  Color _textDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFEDE8FF)
          : const Color(0xFF1A1040);

  Color _textGrey(BuildContext context) => const Color(0xFF9E9AA7);

  @override
  Widget build(BuildContext context) {
    final sumProvider = context.watch<LocalSumProvider>();
    final real_balance = sumProvider.real_totalBalance;

    return Scaffold(
      backgroundColor: _purpleLight(context),
      body: Builder(
        builder: (context) {
          try {
            if (!Hive.isBoxOpen('transactions')) {
              return const Center(
                child: Text("База транзакций еще не открыта"),
              );
            }
            final historyBox = Hive.box<Model_Transaction>('transactions');

            return ValueListenableBuilder(
              valueListenable: historyBox.listenable(),
              builder: (context, Box<Model_Transaction> box, _) {
                final hisTransactions = box.values.toList().reversed.toList();

                return CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [

                    // ── HEADER ──────────────────────────────────────────────
                    SliverToBoxAdapter(
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFAB7FF0), Color(0xFF7C4DCC)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(32),
                            bottomRight: Radius.circular(32),
                          ),
                        ),
                        child: SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Заголовок
                                const Text(
                                  'History',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 20),

                                // Баланс
                                const Text(
                                  'Current Balance',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "${real_balance.toStringAsFixed(2)} KGS",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 34,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -1,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.history_rounded,
                                        size: 14, color: Colors.greenAccent.shade200),
                                    const SizedBox(width: 4),
                                    Text(
                                      'All time transactions',
                                      style: TextStyle(
                                        color: Colors.greenAccent.shade200,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // ── ЗАГОЛОВОК СПИСКА ────────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'All Transactions',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: _textDark(context),
                              ),
                            ),
                            Text(
                              '${hisTransactions.length} total',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: _textGrey(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // ── СПИСОК / ПУСТО ──────────────────────────────────────
                    hisTransactions.isEmpty
                        ? SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.receipt_long_outlined,
                                size: 56,
                                color: _textGrey(context).withOpacity(0.35)),
                            const SizedBox(height: 12),
                            Text(
                              'No transactions yet',
                              style: TextStyle(
                                fontSize: 15,
                                color: _textGrey(context),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                        : SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          final tx = hisTransactions[index];
                          final isIncome = tx.type == 'income';
                          final color = isIncome ? _green : _red;

                          return Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                            child: Material(
                              color: _cardBg(context),
                              borderRadius: BorderRadius.circular(18),
                              elevation: 0,
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Строка транзакции
                                    Row(
                                      children: [
                                        // Иконка
                                        Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: color.withOpacity(0.1),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            isIncome
                                                ? Icons.arrow_downward_rounded
                                                : Icons.arrow_upward_rounded,
                                            color: color,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 12),

                                        // Детали
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                tx.category,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: _textDark(context),
                                                ),
                                              ),
                                              if (tx.comment.isNotEmpty) ...[
                                                const SizedBox(height: 2),
                                                Text(
                                                  tx.comment,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: _textGrey(context),
                                                    fontStyle: FontStyle.italic,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),

                                        // Сумма
                                        Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              '${isIncome ? '+' : '-'}${tx.amount.toStringAsFixed(2)} KGS',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: color,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${tx.date.day}/${tx.date.month.toString().padLeft(2, '0')}/${tx.date.year}',
                                              style: TextStyle(
                                                  fontSize: 11, color: _textGrey(context)),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),

                                    // Wallet balance at point
                                    if (tx.balanceAtPoint != null) ...[
                                      const SizedBox(height: 10),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: _purpleLight(context),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.account_balance_wallet_outlined,
                                              size: 13,
                                              color: _purple2,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              'Wallet: ${tx.balanceAtPoint!.toStringAsFixed(2)} KGS',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: _purple2,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: hisTransactions.length,
                      ),
                    ),

                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
                  ],
                );
              },
            );
          } catch (e) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  "Fatal Error: $e",
                  style: const TextStyle(
                    color: _red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }
        },
      ),
    );
  }
}