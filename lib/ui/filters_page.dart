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
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _searchDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blueAccent,
              onPrimary: Colors.white,
              onSurface: Colors.black,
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

    // Логика фильтрации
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

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Фильтр операций",
          style: TextStyle(color: Colors.black87),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: myGradient),
        ),
      ),
      backgroundColor: Colors.white, // Светлый фон как на скринах
      body: Column(
        children: [
          // 1. Верхний ряд кнопок-фильтров
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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

          // 2. Динамическая панель под фильтрами
          _buildDynamicFilterOptions(),

          const Divider(height: 1, color: Colors.grey),

          // 3. Список транзакций
          Expanded(
            child: displayList.isEmpty
                ? const Center(
              child: Text(
                'Нет операций',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: displayList.length,
              itemBuilder: (context, index) {
                final transaction = displayList[index];
                // Здесь вызывай свой компонент отрисовки элемента списка
                // Возвращаем заглушку, если ItemTransaction еще не готов
                return ItemTransaction(transaction: transaction);
              },
            ),
          ),
        ],
      ),
    );
  }

  // Виджет для верхних кнопок
  Widget _buildFilterChip(String label) {
    final bool isSelected = _activeFilter == label;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: Colors.blueAccent.shade100, // Подставь свой цвет из темы
      backgroundColor: Colors.grey.shade100,
      onSelected: (bool selected) {
        if (selected) {
          setState(() {
            _activeFilter = label;
            // Сбрасываем под-фильтры при смене основной вкладки, если нужно
            if (label != 'Category') _nameCategory = '';
            if (label != 'Date') _searchDate = null;
            if (label != 'SearchWord') {
              _searchController.clear();
              _currentSearchQuery = '';
            }
          });
        }
      },
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? Colors.transparent : Colors.grey.shade300,
        ),
      ),
    );
  }

  // Динамическая отрисовка панели под основным фильтром
  Widget _buildDynamicFilterOptions() {
    if (_activeFilter == 'Category') {
      return Container(
        height: 100,
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: allCategories.length,
          itemBuilder: (context, index) {
            final cat = allCategories[index];
            final isSelected = _nameCategory == cat.name;
            return GestureDetector(
              onTap: () => setState(() => _nameCategory = cat.name),
              child: Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: isSelected
                          ? Colors.grey.shade300
                          : Colors.transparent,
                      child: CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.white,
                        // Замени на иконку из твоей модели, если она там есть
                        child: Icon(
                            Icons.category,
                            color: isSelected ? Colors.red : Colors.black54
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      cat.name,
                      style: const TextStyle(fontSize: 12, color: Colors.black87),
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: MyTextField(
          controller: _searchController,
          hintText: 'Поиск по комментарию...',
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
        ),
      );
    }

    if (_activeFilter == 'Date') {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: GestureDetector(
          onTap: () => _pickDate(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: Colors.grey),
                const SizedBox(width: 12),
                Text(
                  _searchDate != null
                      ? DateFormat('dd/MM/yyyy').format(_searchDate!)
                      : 'ДД/ММ/ГГГГ',
                  style: TextStyle(
                    color: _searchDate != null ? Colors.black87 : Colors.grey,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}