import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fatigue Trends')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildWeeklyChart(context),
            const SizedBox(height: 30),
            _buildSessionSummary(context),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyChart(BuildContext context) {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Weekly Fatigue Average', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: [
                      const FlSpot(0, 30),
                      const FlSpot(1, 45),
                      const FlSpot(2, 35),
                      const FlSpot(3, 60),
                      const FlSpot(4, 40),
                      const FlSpot(5, 25),
                      const FlSpot(6, 30),
                    ],
                    isCurved: true,
                    color: Theme.of(context).colorScheme.primary,
                    barWidth: 4,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionSummary(BuildContext context) {
    return Column(
      children: List.generate(3, (index) => _buildSessionItem(context, index)),
    );
  }

  Widget _buildSessionItem(BuildContext context, int index) {
    final dates = ["Feb 24, 2026", "Feb 23, 2026", "Feb 22, 2026"];
    final durations = ["1h 20m", "45m", "2h 10m"];
    final scores = [85, 92, 78];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.history)),
        title: Text(dates[index]),
        subtitle: Text('Duration: ${durations[index]}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${scores[index]}%', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
            const Text('Focus', style: TextStyle(fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
