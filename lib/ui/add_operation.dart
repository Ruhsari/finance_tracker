import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/model_category.dart';
import '../models/model_transaction.dart';
import '../states/currencyProvider.dart';
import '../states/local_sum_provider.dart';
import '../components/my_textfield.dart';

class AddOperation extends StatefulWidget {
  const AddOperation({super.key});
  @override
  State<AddOperation> createState() => _AddOperationState();
}

class _AddOperationState extends State<AddOperation> {
  final TextEditingController _sumController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();

  late List<Model_category> redCategories;
  late List<Model_category> greenCategories;

  // ДОБАВЛЕНО: Общий список для всех категорий
  List<Model_category> allCategories = [];

  String _selectedType = 'outcome';
  String _selectedCategory = '';

  @override
  void initState() {
    super.initState();
    redCategories = Model_category.getRedCategories();
    greenCategories = Model_category.getGreenCategories();

    // ДОБАВЛЕНО: Заполняем общий список всеми доступными категориями
    allCategories.addAll(redCategories);
    allCategories.addAll(greenCategories);

    Future.microtask(() {
      context.read<CurrencyProvider>().fetchCurrency();
    });

    _sumController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _sumController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  void makeTransaction() {
    final double? enteredAmount = double.tryParse(_sumController.text);
    final sumProvider = Provider.of<LocalSumProvider>(context, listen: false);
    final currencyProv = Provider.of<CurrencyProvider>(context, listen: false);

    if (_selectedCategory.isEmpty) {
      _showSnackBar('Выберите категорию');
      return;
    }
    if (enteredAmount == null || enteredAmount <= 0.0) {
      _showSnackBar('Введите корректную сумму');
      return;
    }

    // Проверка баланса только для расходов
    if (_selectedType == 'outcome' && !sumProvider.canAfford(enteredAmount)) {
      _showSnackBar('Недостаточно средств для совершения транзакции');
      return;
    }

    double finalTodayUsd = currencyProv.convertToUsd(enteredAmount);

    double newBalance = sumProvider.real_totalBalance +
        (_selectedType == 'income' ? enteredAmount : -enteredAmount);

    final transaction = Model_Transaction(
      id: const Uuid().v4(),
      type: _selectedType,
      amount: enteredAmount,
      category: _selectedCategory,
      date: DateTime.now(),
      comment: _commentController.text,
      dollarSum: finalTodayUsd,
      balanceAtPoint: newBalance,
    );

    Hive.box<Model_Transaction>('transactions').add(transaction);

    sumProvider.refresh();
    Navigator.pop(context);
  }

  Widget _buildFilterChip(String label, String type) {
    final bool isSelected = _selectedType == type;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedColor: type == 'income' ? Colors.green.shade400 : Colors.red.shade400,
      backgroundColor: Colors.grey.shade200,
      onSelected: (bool selected) {
        if (selected) {
          setState(() {
            _selectedType = type;
            _selectedCategory = ''; // Сбрасываем выбранную категорию при смене типа
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final sumProvider = context.watch<LocalSumProvider>();
    final currencyProv = context.watch<CurrencyProvider>();

    final double currentInput = double.tryParse(_sumController.text) ?? 0.0;
    final String usdEquivalent = currencyProv.convertToUsd(currentInput).toStringAsFixed(2);

    return Scaffold(
      backgroundColor: Colors.blueAccent.shade100,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'USD: ${currencyProv.dollarCourse} KGS',
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        margin: const EdgeInsets.only(top: 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Text(
                  'Доступный баланс: ${sumProvider.real_totalBalance} KGS',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildFilterChip('Доход', 'income'),
                  const SizedBox(width: 16),
                  _buildFilterChip('Расход', 'outcome'),
                ],
              ),
              const SizedBox(height: 24),

              MyTextField(
                controller: _sumController,
                hintText: '0.00',
                prefixText: 'KGS  ',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey.shade50,
                ),
                child: Row(
                  children: [
                    const Text('USD  ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(usdEquivalent, style: TextStyle(color: Colors.grey.shade700)),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              MyTextField(
                controller: _commentController,
                hintText: 'Комментарий/Источник',
              ),
              const SizedBox(height: 24),

              const Center(
                child: Text('Выберите категорию', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 16),

              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  // ИСПРАВЛЕНО: Теперь используем allCategories
                  itemCount: allCategories.length,
                  itemBuilder: (context, index) {
                    final cat = allCategories[index];
                    final isSelected = _selectedCategory == cat.name;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategory = cat.name),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 16.0),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: isSelected
                                  ? (_selectedType == 'income' ? Colors.green : Colors.red)
                                  : Colors.grey.shade200,
                              child: CircleAvatar(
                                radius: 27,
                                backgroundColor: Colors.white,
                                child: Icon(
                                  Icons.category,
                                  color: isSelected
                                      ? (_selectedType == 'income' ? Colors.green : Colors.red)
                                      : Colors.grey.shade400,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              cat.name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? Colors.black87 : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 32),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedType == 'income' ? Colors.green : Colors.redAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: makeTransaction,
                child: const Text(
                  'Добавить операцию',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}