import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/model_transaction.dart';
import '../states/local_sum_provider.dart';

void deleteAcceptDialog({
  required BuildContext context,
  required Model_Transaction modelTransaction,
}) {
  showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Удалить операцию?'),
        content: const Text('Вы уверены, что хотите удалить эту запись? Баланс будет пересчитан.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Отмена', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              // Удаляем объект из Hive
              // Метод delete() доступен, если твоя модель наследуется от HiveObject
              await modelTransaction.delete();

              // Обновляем интерфейс и баланс
              if (context.mounted) {
                Provider.of<LocalSumProvider>(context, listen: false).refresh();
              }

              // Закрываем диалог
              Navigator.pop(dialogContext);
            },
            child: const Text('Удалить', style: TextStyle(color: Colors.white)),
          ),
        ],
      );
    },
  );
}