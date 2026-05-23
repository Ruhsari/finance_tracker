import 'package:flutter/cupertino.dart';
import 'package:hive/hive.dart';

import '../models/model_transaction.dart';

class LocalSumProvider with ChangeNotifier {

  List<Model_Transaction> get transactions {
    // Читаем из единой базы
    final box = Hive.box<Model_Transaction>('transactions');
    return box.values.toList().reversed.toList();
  }

  double get real_totalBalance {
    try {
      // И здесь тоже
      final box = Hive.box<Model_Transaction>('transactions');

      double total = 0.0;
      for (var item in box.values) {
        if (item.type == 'income') {
          total += item.amount;
        } else {
          total -= item.amount;
        }
      }
      return total;
    } catch (e) {
      print("Error in balance calculation: $e");
      return 0.0;
    }
  }

  List<Model_Transaction> sortCategoryListTransactions(String categoryName) {
    final box = Hive.box<Model_Transaction>('transactions');
    return box.values.where((item) => item.category == categoryName).toList();
  }

  List<Model_Transaction> sortDateListTransactions(DateTime date) {
    final box = Hive.box<Model_Transaction>('transactions');
    return box.values
        .where(
          (item) =>
      item.date.day == date.day &&
          item.date.month == date.month &&
          item.date.year == date.year,
    )
        .toList();
  }

  List<Model_Transaction> sortTypeTransactions(String type) {
    final box = Hive.box<Model_Transaction>('transactions');
    return box.values.where((item) => item.type == type).toList();
  }

  List<Model_Transaction> querySearchListCommentTransactions(String query) {
    final box = Hive.box<Model_Transaction>('transactions');
    if (query.isEmpty) return box.values.toList();

    return box.values
        .where(
          (item) => item.comment.toLowerCase().contains(query.toLowerCase()),
    )
        .toList();
  }

  bool canAfford(double amount) {
    return real_totalBalance >= amount;
  }

  void refresh() {
    notifyListeners();
  }
}