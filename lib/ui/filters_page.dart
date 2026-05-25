import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../components/myGradient.dart';
import '../models/model_category.dart';
import '../models/model_transaction.dart';
import '../states/local_sum_provider.dart';
import '../components/item_transaction.dart';
import '../components/my_textfield.dart';

class FiltersPage extends StatefulWidget {
  const FiltersPage({super.key});

  @override
  State<FiltersPage> createState() => _FiltersPageState();
}

class _FiltersPageState extends State<FiltersPage> {
  String _activeFilter = 'Income';
  String _currentSearchQuery = '';
  DateTime? _searchDate;
  String _nameCategory = '';

  late List<Model_category> redCategories;
  late List<Model_category> greenCategories;
  List<Model_category> allCategories = [];

  final TextEditingController _searchController = TextEditingController();

  // ─── Акцентные цвета (одинаковы в обеих темах) ───────────────────────────
  static const Color _purple1 = Color(0xFFAB7FF0);
  static const Color _purple2 = Color(0xFF7C4DCC);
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
  void initState() {
    super.initState();
    redCategories = Model_category.getRedCategories();
    greenCategories = Model_category.getGreenCategories();
    allCategories.addAll(redCategories);
    allCategories.addAll(greenCategories);

    _searchController.addListener(() {
      setState(() {
        _currentSearchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _searchDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? const ColorScheme.dark(
              primary: Color(0xFFAB7FF0),
              onPrimary: Colors.white,
              surface: Color(0xFF2A1F45),
              onSurface: Color(0xFFEDE8FF),
            )
                : const ColorScheme.light(
              primary: Color(0xFF7C4DCC),
              onPrimary: Colors.white,
              onSurface: Color(0xFF1A1040),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _searchDate) {
      setState(() {
        _searchDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final sumProvider = Provider.of<LocalSumProvider>(context);

    final List<Model_Transaction> allTransactions = sumProvider.transactions;
    List<Model_Transaction> displayList = [];

    // ── ЛОГИКА ФИЛЬТРАЦИИ (не тронута) ──────────────────────────────────────
    switch (_activeFilter) {
      case 'Income':
        displayList = allTransactions.where((t) => t.type == 'income').toList();
        break;
      case 'Outcome':
        displayList = allTransactions.where((t) => t.type == 'outcome').toList();
        break;
      case 'Category':
        if (_nameCategory.isNotEmpty) {
          displayList = allTransactions.where((t) => t.category == _nameCategory).toList();
        } else {
          displayList = allTransactions;
        }
        break;
      case 'Date':
        if (_searchDate != null) {
          displayList = allTransactions.where((t) =>
          t.date.year == _searchDate!.year &&
              t.date.month == _searchDate!.month &&
              t.date.day == _searchDate!.day).toList();
        }
        break;
      case 'SearchWord':
        if (_currentSearchQuery.isNotEmpty) {
          displayList = allTransactions.where((t) =>
              t.comment.toLowerCase().contains(_currentSearchQuery.toLowerCase())).toList();
        } else {
          displayList = allTransactions;
        }
        break;
    }
    // ────────────────────────────────────────────────────────────────────────

    return Scaffold(
      backgroundColor: _purpleLight(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _cardBg(context),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _purple2.withOpacity(0.10),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(Icons.arrow_back_ios_new_rounded,
                color: _textDark(context), size: 18),
          ),
        ),
        title: Text(
          'Filter Transactions',
          style: TextStyle(
            color: _textDark(context),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── 1. Фильтр-чипы ─────────────────────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                _buildFilterChip('Income'),
                const SizedBox(width: 8),
                _buildFilterChip('Outcome'),
                const SizedBox(width: 8),
                _buildFilterChip('Category'),
                const SizedBox(width: 8),
                _buildFilterChip('Date'),
                const SizedBox(width: 8),
                _buildFilterChip('SearchWord'),
              ],
            ),
          ),

          // ── 2. Динамическая панель ──────────────────────────────────────
          _buildDynamicFilterOptions(),

          // ── 3. Заголовок списка ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${displayList.length} transactions',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _textDark(context),
                  ),
                ),
                Text(
                  _activeFilter,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _purple2,
                  ),
                ),
              ],
            ),
          ),

          // ── 4. Список транзакций ────────────────────────────────────────
          Expanded(
            child: displayList.isEmpty
                ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 56, color: _textGrey(context).withOpacity(0.35)),
                  const SizedBox(height: 12),
                  Text(
                    'No transactions found',
                    style: TextStyle(
                      color: _textGrey(context),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              itemCount: displayList.length,
              itemBuilder: (context, index) {
                final transaction = displayList[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: _cardBg(context),
                    borderRadius: BorderRadius.circular(18),
                    elevation: 0,
                    child: ItemTransaction(transaction: transaction),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── Чип фильтра ───────────────────────────────────────────────────────────
  Widget _buildFilterChip(String label) {
    final bool isSelected = _activeFilter == label;

    final Map<String, IconData> icons = {
      'Income':     Icons.arrow_downward_rounded,
      'Outcome':    Icons.arrow_upward_rounded,
      'Category':   Icons.grid_view_rounded,
      'Date':       Icons.calendar_today_outlined,
      'SearchWord': Icons.search_rounded,
    };

    return GestureDetector(
      onTap: () {
        setState(() {
          _activeFilter = label;
          if (label != 'Category') _nameCategory = '';
          if (label != 'Date') _searchDate = null;
          if (label != 'SearchWord') {
            _searchController.clear();
            _currentSearchQuery = '';
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? _purple2 : _cardBg(context),
          borderRadius: BorderRadius.circular(30),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: _purple2.withOpacity(0.30),
              blurRadius: 12,
              offset: const Offset(0, 4),
            )
          ]
              : [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icons[label] ?? Icons.filter_list,
              size: 15,
              color: isSelected ? Colors.white : _textGrey(context),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : _textGrey(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Динамическая панель ───────────────────────────────────────────────────
  Widget _buildDynamicFilterOptions() {
    if (_activeFilter == 'Category') {
      return SizedBox(
        height: 108,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          itemCount: allCategories.length,
          itemBuilder: (context, index) {
            final cat = allCategories[index];
            final isSelected = _nameCategory == cat.name;
            return GestureDetector(
              onTap: () => setState(() => _nameCategory = cat.name),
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
                        color: isSelected ? _purple2 : _cardBg(context),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: isSelected
                                ? _purple2.withOpacity(0.30)
                                : Colors.black.withOpacity(0.06),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          )
                        ],
                      ),
                      child: Icon(
                        Icons.category_outlined,
                        color: isSelected ? Colors.white : _textGrey(context),
                        size: 22,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      cat.name,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: isSelected ? _purple2 : _textGrey(context),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }

    if (_activeFilter == 'SearchWord') {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: _cardBg(context),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: _textGrey(context), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  style: TextStyle(
                    fontSize: 14,
                    color: _textDark(context),
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search by comment...',
                    hintStyle: TextStyle(color: _textGrey(context), fontSize: 14),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_activeFilter == 'Date') {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
        child: GestureDetector(
          onTap: () => _pickDate(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: _cardBg(context),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _purpleLight(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.calendar_today_outlined,
                      color: _purple2, size: 18),
                ),
                const SizedBox(width: 14),
                Text(
                  _searchDate != null
                      ? DateFormat('dd / MM / yyyy').format(_searchDate!)
                      : 'Select date',
                  style: TextStyle(
                    color: _searchDate != null ? _textDark(context) : _textGrey(context),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Icon(Icons.chevron_right, color: _textGrey(context).withOpacity(0.5), size: 20),
              ],
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}