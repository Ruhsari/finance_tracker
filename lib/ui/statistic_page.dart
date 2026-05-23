import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../components/myGradient.dart';
import '../states/local_sum_provider.dart';

class StatisticPage extends StatelessWidget {
  const StatisticPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sumProvider = context.watch<LocalSumProvider>();
    final transactions = sumProvider.transactions;

    List<FlSpot> incomeSpots = [];
    List<FlSpot> outcomeSpots = [];
    List<FlSpot> balanceSpots = [];

    // Переменные для поиска масштаба графиков
    double maxLinesAmount = 0.0;
    double maxBalance = -double.infinity;
    double minBalance = double.infinity;

    // 1. ВЫСЧИТЫВАЕМ НАЧАЛЬНЫЙ БАЛАНС (все операции до окна в 30 дней)
    double initialBalance = 0;
    DateTime thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    DateTime startOfWindow = DateTime(thirtyDaysAgo.year, thirtyDaysAgo.month, thirtyDaysAgo.day);

    for (var tx in transactions) {
      DateTime tDate = DateTime(tx.date.year, tx.date.month, tx.date.day);
      if (tDate.isBefore(startOfWindow)) {
        if (tx.type == 'income') initialBalance += tx.amount;
        else if (tx.type == 'outcome') initialBalance -= tx.amount;
      }
    }

    double runningBalance = initialBalance;

    // Сбор данных по расходам для круговой диаграммы за последние 30 дней
    Map<String, double> categoryExpenses = {};
    double totalOutcomeSum = 0.0;

    // 2. СЧИТАЕМ ОПЕРАЦИИ ПО ДНЯМ (За последние 30 дней)
    for (int i = 30; i >= 0; i--) {
      DateTime date = DateTime.now().subtract(Duration(days: i));
      double dayIncome = 0;
      double dayOutcome = 0;

      for (var tx in transactions) {
        if (tx.date.day == date.day &&
            tx.date.month == date.month &&
            tx.date.year == date.year) {
          if (tx.type == 'income') {
            dayIncome += tx.amount;
          } else if (tx.type == 'outcome') {
            dayOutcome += tx.amount;

            // Накапливаем сумму для круговой диаграммы категорий
            categoryExpenses[tx.category] = (categoryExpenses[tx.category] ?? 0) + tx.amount;
            totalOutcomeSum += tx.amount;
          }
        }
      }

      runningBalance += (dayIncome - dayOutcome);
      double x = (30 - i).toDouble();

      // Поиск минимумов/максимумов для масштабирования осей
      if (dayIncome > maxLinesAmount) maxLinesAmount = dayIncome;
      if (dayOutcome > maxLinesAmount) maxLinesAmount = dayOutcome;
      if (runningBalance > maxBalance) maxBalance = runningBalance;
      if (runningBalance < minBalance) minBalance = runningBalance;

      incomeSpots.add(FlSpot(x, dayIncome));
      outcomeSpots.add(FlSpot(x, dayOutcome));
      balanceSpots.add(FlSpot(x, runningBalance));
    }

    // Дефолтные масштабы, если база пуста
    if (maxLinesAmount == 0) maxLinesAmount = 1000;
    if (maxBalance == -double.infinity) maxBalance = 1000;
    if (minBalance == double.infinity) minBalance = 0;

    double linesMaxY = maxLinesAmount * 1.2;

    // Динамический масштаб для графика баланса (чтобы учитывался уход в минус)
    double balanceMaxY = maxBalance + (maxBalance.abs() * 0.1 + 100);
    double balanceMinY = minBalance - (minBalance.abs() * 0.1 + 100);

    // Палитра цветов для круговой диаграммы категорий
    final List<Color> categoryColors = [
      Colors.redAccent,
      Colors.orangeAccent,
      Colors.amber,
      Colors.blueAccent,
      Colors.purpleAccent,
      Colors.teal,
      Colors.pinkAccent,
      Colors.indigoAccent,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Статистика", style: TextStyle(color: Colors.black87)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: myGradient),
        ),
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- ГРАФИК 1: ДОХОДЫ И РАСХОДЫ ---
              const Center(
                child: Text(
                  "Доходы и Расходы",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 250,
                child: LineChart(
                  _buildLineChartData(
                    maxY: linesMaxY,
                    minY: 0,
                    lines: [
                      _lineData(incomeSpots, Colors.green),
                      _lineData(outcomeSpots, Colors.redAccent),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _legendItem("Доходы", Colors.green),
                  const SizedBox(width: 24),
                  _legendItem("Расходы", Colors.redAccent),
                ],
              ),

              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Divider(color: Colors.black12, thickness: 1),
              ),

              // --- ГРАФИК 2: ГРАФИК БАЛАНСА ---
              const Center(
                child: Text(
                  "Динамика общего баланса",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 250,
                child: LineChart(
                  _buildLineChartData(
                    maxY: balanceMaxY,
                    minY: balanceMinY,
                    lines: [
                      _lineData(balanceSpots, Colors.indigo, isBold: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(child: _legendItem("Текущий баланс (KGS)", Colors.indigo)),

              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Divider(color: Colors.black12, thickness: 1),
              ),

              // --- ГРАФИК 3: РАСХОДЫ ПО КАТЕГОРИЯМ (КРУГОВАЯ ДИАГРАММА) ---
              const Center(
                child: Text(
                  "Структура расходов по категориям",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 25),

              totalOutcomeSum == 0
                  ? const SizedBox(
                height: 150,
                child: Center(
                  child: Text("Нет расходов за этот период", style: TextStyle(color: Colors.grey)),
                ),
              )
                  : Column(
                children: [
                  SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 40,
                        sections: categoryExpenses.entries.map((entry) {
                          final int index = categoryExpenses.keys.toList().indexOf(entry.key);
                          final Color color = categoryColors[index % categoryColors.length];
                          final double percentage = (entry.value / totalOutcomeSum) * 100;

                          return PieChartSectionData(
                            color: color,
                            value: entry.value,
                            title: '${percentage.toStringAsFixed(1)}%',
                            radius: 50,
                            titleStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Легенда категорий со списком сумм
                  Wrap(
                    spacing: 16,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: categoryExpenses.entries.map((entry) {
                      final int index = categoryExpenses.keys.toList().indexOf(entry.key);
                      final Color color = categoryColors[index % categoryColors.length];
                      return _legendItem(
                          "${entry.key} (${entry.value.toStringAsFixed(0)} KGS)",
                          color
                      );
                    }).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // Универсальный генератор параметров линейных графиков
  LineChartData _buildLineChartData({
    required double maxY,
    required double minY,
    required List<LineChartBarData> lines
  }) {
    double interval = (maxY - minY) / 4;
    if (interval <= 0) interval = 1.0;

    return LineChartData(
      maxY: maxY,
      minY: minY,
      gridData: const FlGridData(
        show: true,
        drawVerticalLine: false,
        drawHorizontalLine: true,
      ),
      titlesData: FlTitlesData(
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 5,
            reservedSize: 25,
            getTitlesWidget: (value, meta) {
              if (value == 30) return const Text('Сегодня', style: TextStyle(fontSize: 9));
              if (value == 0) return const Text('30 дн.', style: TextStyle(fontSize: 9));
              return Text('-${(30 - value).toInt()}д', style: const TextStyle(fontSize: 9, color: Colors.black38));
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 55,
            interval: interval,
            getTitlesWidget: (value, meta) {
              if (value == maxY || value == minY) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(
                  _formatYAxis(value),
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: Colors.black54),
                ),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: const Border(bottom: BorderSide(color: Colors.black12)),
      ),
      lineBarsData: lines,
    );
  }

  LineChartBarData _lineData(List<FlSpot> spots, Color color, {bool isBold = false}) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      curveSmoothness: 0.3,
      color: color,
      barWidth: isBold ? 4 : 2.5,
      isStrokeCapRound: true,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, barData, index) {
          return FlDotCirclePainter(
            radius: spot.y == 0 && !isBold ? 0 : 3, // На нулевых точках скрываем маркеры трат
            color: color,
            strokeWidth: 1.5,
            strokeColor: Colors.white,
          );
        },
      ),
      belowBarData: BarAreaData(
        show: true,
        color: color.withOpacity(0.06),
      ),
    );
  }

  Widget _legendItem(String name, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }

  String _formatYAxis(double value) {
    if (value == 0) return '0';
    if (value.abs() >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value.abs() >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
    return value.toStringAsFixed(0);
  }
}
