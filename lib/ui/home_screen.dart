import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import '../components/deleteAcceptDialog.dart';
import '../components/item_transaction.dart';
import '../components/myGradient.dart';
import '../models/model_transaction.dart';
import '../states/currencyProvider.dart';
import '../states/local_sum_provider.dart';

// ВАЖНО: Убедись, что путь к файлу AddOperation указан верно. 
// Замени путь, если он лежит в другой папке (например, '../ui/add_operation.dart')
import 'add_operation.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Box<Model_Transaction> transactionBox = Hive.box<Model_Transaction>('transactions');

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<CurrencyProvider>().fetchCurrency());
  }

  @override
  Widget build(BuildContext context) {
    final sumProvider = context.watch<LocalSumProvider>();
    final real_balance = sumProvider.real_totalBalance;

    return ValueListenableBuilder(
      valueListenable: transactionBox.listenable(),
      builder: (context, Box<Model_Transaction> box, _) {
        final transactions = box.values.toList().reversed.toList();

        return Scaffold(
          // --- ДОБАВЛЕНА КНОПКА ПЛЮСИКА ---
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              // Переход на экран добавления операции
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddOperation()),
              );
            },
            backgroundColor: Colors.greenAccent.shade400,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 32),
          ),
          // --------------------------------

          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 120.0,
                floating: false,
                pinned: false,
                flexibleSpace: FlexibleSpaceBar(
                  title: const Text("My Wallet"),
                  centerTitle: true,
                  background: Container(
                    decoration: const BoxDecoration(gradient: myGradient),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text('Ваш баланс: '),
                      Text(
                        "${real_balance.toStringAsFixed(2)} KGS",
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(height: 10),
                    ],
                  ),
                ),
              ),

              transactions.isEmpty
                  ? const SliverFillRemaining(
                child: Center(child: Text("No transactions yet")),
              )
                  : SliverList.builder(
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final tx = transactions[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      clipBehavior: Clip.antiAlias,
                      elevation: 1,
                      child: InkWell(
                        splashColor: Colors.yellowAccent.withOpacity(0.7),
                        highlightColor: Colors.green.withOpacity(0.5),
                        onTap: () {
                          deleteAcceptDialog(
                            context: context,
                            modelTransaction: tx,
                          );
                        },
                        child: ItemTransaction(transaction: tx),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}