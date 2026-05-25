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
  List<Model_category> allCategories = [];

  String _selectedType = 'outcome';
  String _selectedCategory = '';

  // ─── Цветовая палитра ────────────────────────────────────────────────────
  static const Color _purple2     = Color(0xFF7C4DCC);
  static const Color _purple1     = Color(0xFFAB7FF0);
  static const Color _purpleLight = Color(0xFFF3EEFF);
  static const Color _cardBg      = Color(0xFFFFFFFF);
  static const Color _textDark    = Color(0xFF1A1040);
  static const Color _textGrey    = Color(0xFF9E9AA7);
  static const Color _green       = Color(0xFF4CAF50);
  static const Color _red         = Color(0xFFE53935);

  @override
  void initState() {
    super.initState();
    redCategories = Model_category.getRedCategories();
    greenCategories = Model_category.getGreenCategories();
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
        backgroundColor: _red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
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

  @override
  Widget build(BuildContext context) {
    final sumProvider = context.watch<LocalSumProvider>();
    final currencyProv = context.watch<CurrencyProvider>();

    final double currentInput = double.tryParse(_sumController.text) ?? 0.0;
    final String usdEquivalent = currencyProv.convertToUsd(currentInput).toStringAsFixed(2);

    final bool isIncome = _selectedType == 'income';
    final Color accentColor = isIncome ? _green : _red;

    return Scaffold(
      backgroundColor: _purpleLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _cardBg,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _purple2.withOpacity(0.10),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                color: _textDark, size: 18),
          ),
        ),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: _purple2.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.currency_exchange, size: 14, color: _textGrey),
              const SizedBox(width: 6),
              Text(
                '1 USD = ${currencyProv.dollarCourse} KGS',
                style: const TextStyle(
                  color: _textDark,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // ── BALANCE HEADER ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                children: [
                  const Text(
                    'Available Balance',
                    style: TextStyle(
                      color: _textGrey,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${sumProvider.real_totalBalance.toStringAsFixed(2)} KGS',
                    style: const TextStyle(
                      color: _textDark,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),

            // ── ОСНОВНАЯ КАРТОЧКА ──────────────────────────────────────────
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: _purple2.withOpacity(0.10),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  // ── Тип операции ─────────────────────────────────────────
                  Row(
                    children: [
                      Expanded(child: _buildTypeButton('Income', 'income')),
                      const SizedBox(width: 12),
                      Expanded(child: _buildTypeButton('Outcome', 'outcome')),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // ── Поле суммы ───────────────────────────────────────────
                  _buildInputLabel('Amount'),
                  const SizedBox(height: 8),
                  _buildAmountField(),
                  const SizedBox(height: 12),

                  // ── USD эквивалент ───────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                    decoration: BoxDecoration(
                      color: _purpleLight,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.attach_money_rounded,
                            size: 16, color: _purple2),
                        const SizedBox(width: 6),
                        Text(
                          '$usdEquivalent USD',
                          style: const TextStyle(
                            color: _purple2,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Комментарий ──────────────────────────────────────────
                  _buildInputLabel('Comment'),
                  const SizedBox(height: 8),
                  _buildCommentField(),
                  const SizedBox(height: 22),

                  // ── Категории ────────────────────────────────────────────
                  _buildInputLabel('Category'),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 96,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: allCategories.length,
                      itemBuilder: (context, index) {
                        final cat = allCategories[index];
                        final isSelected = _selectedCategory == cat.name;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedCategory = cat.name),
                          child: Padding(
                            padding: const EdgeInsets.only(right: 14.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: isSelected ? accentColor : _purpleLight,
                                    shape: BoxShape.circle,
                                    boxShadow: isSelected
                                        ? [
                                      BoxShadow(
                                        color: accentColor.withOpacity(0.30),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      )
                                    ]
                                        : [],
                                  ),
                                  child: Icon(
                                    Icons.category_outlined,
                                    color: isSelected ? Colors.white : _textGrey,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  cat.name,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSelected ? _textDark : _textGrey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Кнопка ──────────────────────────────────────────────
                  GestureDetector(
                    onTap: makeTransaction,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isIncome
                              ? [const Color(0xFF66BB6A), _green]
                              : [const Color(0xFFEF5350), _red],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withOpacity(0.35),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          isIncome ? 'Add Income' : 'Add Expense',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ── Кнопка типа операции ──────────────────────────────────────────────────
  Widget _buildTypeButton(String label, String type) {
    final bool isSelected = _selectedType == type;
    final Color color = type == 'income' ? _green : _red;

    return GestureDetector(
      onTap: () => setState(() {
        _selectedType = type;
        _selectedCategory = '';
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : _purpleLight,
          borderRadius: BorderRadius.circular(14),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: color.withOpacity(0.30),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              type == 'income'
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
              size: 16,
              color: isSelected ? Colors.white : _textGrey,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : _textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Лейбл поля ───────────────────────────────────────────────────────────
  Widget _buildInputLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: _textGrey,
      ),
    );
  }

  // ── Поле суммы ────────────────────────────────────────────────────────────
  Widget _buildAmountField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: _purpleLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Text(
            'KGS',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _sumController,
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _textDark,
              ),
              decoration: const InputDecoration(
                hintText: '0.00',
                hintStyle: TextStyle(color: _textGrey, fontSize: 18),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Поле комментария ──────────────────────────────────────────────────────
  Widget _buildCommentField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: _purpleLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        controller: _commentController,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: _textDark,
        ),
        decoration: const InputDecoration(
          hintText: 'Comment / Source...',
          hintStyle: TextStyle(color: _textGrey, fontSize: 14),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}