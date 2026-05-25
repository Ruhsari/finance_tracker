import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../states/local_sum_provider.dart';

class StatisticPage extends StatelessWidget {
  const StatisticPage({super.key});

  // Акцентные цвета — одинаковы в обеих темах
  static const Color _purple2 = Color(0xFF7C4DCC);
  static const Color _purple1 = Color(0xFFAB7FF0);
  static const Color _green   = Color(0xFF4CAF50);
  static const Color _red     = Color(0xFFE53935);

  @override
  Widget build(BuildContext context) {
    // ─── Тема-зависимая палитра ──────────────────────────────────────────────
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final purpleLight  = isDark ? const Color(0xFF1E1333) : const Color(0xFFF3EEFF);
    final cardBg       = isDark ? const Color(0xFF2A1F45) : const Color(0xFFFFFFFF);
    final textDark     = isDark ? const Color(0xFFEDE8FF) : const Color(0xFF1A1040);
    const textGrey     = Color(0xFF9E9AA7);
    final gridLine     = isDark ? Colors.white.withOpacity(0.07) : Colors.black.withOpacity(0.06);
    final borderColor  = isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.08);
    final tooltipBg    = isDark
        ? const Color(0xFF3D2B6B).withOpacity(0.95)
        : const Color(0xFF1A1040).withOpacity(0.85);
    // ─────────────────────────────────────────────────────────────────────────

    final sumProvider = context.watch<LocalSumProvider>();
    final transactions = sumProvider.transactions;

    List<BarChartGroupData> barGroups = [];
    List<FlSpot> balanceSpots = [];

    double maxBarAmount = 0.0;
    double maxBalance = -double.infinity;
    double minBalance = double.infinity;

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

    Map<String, double> categoryExpenses = {};
    double totalOutcomeSum = 0.0;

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
            categoryExpenses[tx.category] = (categoryExpenses[tx.category] ?? 0) + tx.amount;
            totalOutcomeSum += tx.amount;
          }
        }
      }

      runningBalance += (dayIncome - dayOutcome);
      int x = 30 - i;

      if (dayIncome > maxBarAmount) maxBarAmount = dayIncome;
      if (dayOutcome > maxBarAmount) maxBarAmount = dayOutcome;
      if (runningBalance > maxBalance) maxBalance = runningBalance;
      if (runningBalance < minBalance) minBalance = runningBalance;

      barGroups.add(
        BarChartGroupData(
          x: x,
          barRods: [
            BarChartRodData(
              toY: dayIncome,
              color: _green,
              width: 3.5,
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(2), topRight: Radius.circular(2)),
            ),
            BarChartRodData(
              toY: dayOutcome,
              color: _red,
              width: 3.5,
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(2), topRight: Radius.circular(2)),
            ),
          ],
        ),
      );

      balanceSpots.add(FlSpot(x.toDouble(), runningBalance));
    }

    // Дефолтные значения
    if (maxBarAmount == 0) maxBarAmount = 1000;
    if (maxBalance == -double.infinity) maxBalance = 1000;
    if (minBalance == double.infinity) minBalance = 0;

    double barMaxY = maxBarAmount * 1.2;
    double balanceMaxY = maxBalance + (maxBalance.abs() * 0.1 + 100);
    double balanceMinY = minBalance - (minBalance.abs() * 0.1 + 100);

    final List<Color> categoryColors = [
      _red, Colors.orangeAccent, Colors.amber, _purple1,
      _purple2, Colors.teal, Colors.pinkAccent, Colors.indigoAccent,
    ];

    return Scaffold(
      backgroundColor: purpleLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Statistics',
          style: TextStyle(
            color: textDark,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            _buildCard(
              cardBg: cardBg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cardTitle('Income & Expenses', Icons.bar_chart_rounded, textDark, purpleLight),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 220,
                    child: BarChart(_buildBarChartData(barMaxY, barGroups, textGrey, gridLine, borderColor, tooltipBg)),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _legendItem('Income', _green, textGrey),
                      const SizedBox(width: 24),
                      _legendItem('Outcome', _red, textGrey),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            _buildCard(
              cardBg: cardBg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cardTitle('Balance Trend', Icons.show_chart_rounded, textDark, purpleLight),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 220,
                    child: LineChart(
                      _buildLineChartData(balanceMaxY, balanceMinY, balanceSpots, textGrey, gridLine, borderColor, tooltipBg),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(child: _legendItem('Balance (KGS)', _purple2, textGrey)),
                ],
              ),
            ),

            const SizedBox(height: 16),

            _buildCard(
              cardBg: cardBg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cardTitle('Expense Breakdown', Icons.pie_chart_outline_rounded, textDark, purpleLight),
                  const SizedBox(height: 16),
                  totalOutcomeSum == 0
                      ? SizedBox(
                    height: 120,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.receipt_long_outlined,
                              size: 40, color: textGrey.withOpacity(0.4)),
                          const SizedBox(height: 8),
                          Text(
                            'No expenses this period',
                            style: TextStyle(color: textGrey, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  )
                      : Column(
                    children: [
                      SizedBox(
                        height: 200,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 3,
                            centerSpaceRadius: 44,
                            sections: categoryExpenses.entries.map((entry) {
                              final int index =
                              categoryExpenses.keys.toList().indexOf(entry.key);
                              final Color color =
                              categoryColors[index % categoryColors.length];
                              final double percentage =
                                  (entry.value / totalOutcomeSum) * 100;
                              return PieChartSectionData(
                                color: color,
                                value: entry.value,
                                title: '${percentage.toStringAsFixed(1)}%',
                                radius: 52,
                                titleStyle: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 16,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: categoryExpenses.entries.map((entry) {
                          final int index =
                          categoryExpenses.keys.toList().indexOf(entry.key);
                          final Color color =
                          categoryColors[index % categoryColors.length];
                          return _legendItem(
                              '${entry.key} (${entry.value.toStringAsFixed(0)} KGS)',
                              color, textGrey);
                        }).toList(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child, required Color cardBg}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9C6FDE).withOpacity(0.10),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _cardTitle(String title, IconData icon, Color textDark, Color purpleLight) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: purpleLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: _purple2, size: 18),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: textDark,
          ),
        ),
      ],
    );
  }

  Widget _legendItem(String name, Color color, Color textGrey) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(name,
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w500, color: textGrey)),
      ],
    );
  }

  String _formatYAxis(double value) {
    if (value == 0) return '0';
    if (value.abs() >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value.abs() >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
    return value.toStringAsFixed(0);
  }

  BarChartData _buildBarChartData(double maxY, List<BarChartGroupData> barGroups,
      Color textGrey, Color gridLine, Color borderColor, Color tooltipBg) {
    double interval = maxY / 4;
    if (interval <= 0) interval = 1.0;

    return BarChartData(
      maxY: maxY,
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          tooltipBgColor: tooltipBg,
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            final isIncome = rodIndex == 0;
            return BarTooltipItem(
              '${isIncome ? "Income" : "Outcome"}\n${rod.toY.toStringAsFixed(0)} KGS',
              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
            );
          },
        ),
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        drawHorizontalLine: true,
        getDrawingHorizontalLine: (_) => FlLine(color: gridLine, strokeWidth: 1),
      ),
      titlesData: FlTitlesData(
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 25,
            getTitlesWidget: (value, meta) {
              if (value % 5 != 0) return const SizedBox.shrink();
              if (value == 30) return Text('Today', style: TextStyle(fontSize: 9, color: textGrey));
              if (value == 0) return Text('30d', style: TextStyle(fontSize: 9, color: textGrey));
              return Text('-${(30 - value).toInt()}d',
                  style: TextStyle(fontSize: 9, color: textGrey));
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 45,
            interval: interval,
            getTitlesWidget: (value, meta) {
              if (value == maxY || value == 0) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(_formatYAxis(value),
                    style: TextStyle(fontSize: 10, color: textGrey)),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(
          show: true,
          border: Border(bottom: BorderSide(color: borderColor))),
      barGroups: barGroups,
    );
  }

  LineChartData _buildLineChartData(double maxY, double minY, List<FlSpot> spots,
      Color textGrey, Color gridLine, Color borderColor, Color tooltipBg) {
    double interval = (maxY - minY) / 4;
    if (interval <= 0) interval = 1.0;

    return LineChartData(
      maxY: maxY,
      minY: minY,
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          tooltipBgColor: tooltipBg,
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              return LineTooltipItem(
                'Balance\n${spot.y.toStringAsFixed(0)} KGS',
                const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              );
            }).toList();
          },
        ),
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (_) => FlLine(color: gridLine, strokeWidth: 1),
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
              if (value == 30)
                return Text('Today', style: TextStyle(fontSize: 9, color: textGrey));
              if (value == 0)
                return Text('30d', style: TextStyle(fontSize: 9, color: textGrey));
              return Text('-${(30 - value).toInt()}d',
                  style: TextStyle(fontSize: 9, color: textGrey));
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 45,
            interval: interval,
            getTitlesWidget: (value, meta) {
              if (value == maxY || value == minY) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(_formatYAxis(value),
                    style: TextStyle(fontSize: 10, color: textGrey)),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(
          show: true,
          border: Border(bottom: BorderSide(color: borderColor))),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          curveSmoothness: 0.3,
          color: _purple2,
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                _purple2.withOpacity(0.20),
                _purple2.withOpacity(0.0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ],
    );
  }
}