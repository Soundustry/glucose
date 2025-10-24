import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:glucose/model/blood_glucose_item.dart';
import 'package:hexcolor/hexcolor.dart';
import 'check_dialog.dart';

class FlLineChart extends StatefulWidget {
  final List<BloodGlucoseItem> list;
  final VoidCallback onDeleteAll;
  final Function(List<BloodGlucoseItem>) onDeleteChecks;

  const FlLineChart({
    super.key, 
    required this.list,
    required this.onDeleteAll,
    required this.onDeleteChecks,
  });

  @override
  // ignore: library_private_types_in_public_api
  _FlLineChartState createState() => _FlLineChartState();
}

class _FlLineChartState extends State<FlLineChart> {
  double minX = 0;
  double maxX = 100;

  List<Color> gradientColors = [
    const Color(0xff23b6e6),
    const Color(0xff02d39a),
  ];

  bool showAvg = false;

  Widget leftTitles(double value, TitleMeta meta) {
    var style = const TextStyle(fontSize: 12, color: Colors.white70);

    // 전체 측정 결과 좌측 라인 값
    String text = [0.05, 0.1, 0.15, 0.2, 0.25, 0.3].contains((value * 100).roundToDouble() / 100)
        ? value.toStringAsFixed(2)
        : '';
    return SideTitleWidget(
      axisSide: meta.axisSide,
      child: Text(text, style: style, textAlign: TextAlign.right),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ButtonStyle style = ElevatedButton.styleFrom(
      backgroundColor: HexColor('#212123'),
    );

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '전체 측정 결과',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 22),
              ),
              ElevatedButton(
                style: style,
                child: Text(
                  showAvg ? '7일 평균' : '변경률',
                  style: TextStyle(
                      fontSize: 14,
                      color: showAvg ? Colors.blueAccent.withOpacity(0.7) : Colors.amber),
                ),
                onPressed: () {
                  setState(() {
                    showAvg = !showAvg;
                  });
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20,),
        Container(
          padding: const EdgeInsets.only(bottom: 20, top: 12, right: 16, left: 16),
          color: HexColor('#212123'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  TextButton.icon(
                    onPressed: widget.onDeleteAll,
                    style: TextButton.styleFrom(
                        foregroundColor: HexColor('#444444'),
                        backgroundColor: Colors.amber
                    ),
                    icon: Icon(Icons.delete_rounded, color: HexColor('#444444')),
                    label: const Text("All"),
                  ),
                  const SizedBox(width: 20,),
                  TextButton.icon(
                    onPressed: _showCheckDialog,  // 여기에 수정된 호출 부분
                    style: TextButton.styleFrom(
                        foregroundColor: HexColor('#444444'),
                        backgroundColor: Colors.amber
                    ),
                    icon: Icon(Icons.delete_sweep_rounded, color: HexColor('#444444')),
                    label: const Text("Check"),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              AspectRatio(
                aspectRatio: 1,
                child: LineChart(
                  showAvg ? avgChart() : mainChart(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  LineChartData mainChart() {
    return LineChartData(
      gridData: const FlGridData(
        show: true,
        drawVerticalLine: false,
      ),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: leftTitles,
            reservedSize: 40,
          ),
        ),
        rightTitles: const AxisTitles(),
        topTitles: const AxisTitles(),
      ),
      borderData: FlBorderData(
        show: false,
        border: Border.all(color: const Color(0xff37434d), width: 1),
      ),
      minY: 0,
      maxY: 0.3,
      lineBarsData: [
        LineChartBarData(
          spots: widget.list
              .asMap()
              .entries
              .map((entry) => FlSpot(
              entry.key.toDouble(),
              entry.value.glucose < 0 ? 0 : entry.value.glucose))
              .toList(),
          isCurved: true,
          color: Colors.white,
          barWidth: 5,
          isStrokeCapRound: true,
          dotData: const FlDotData(
            show: false,
          ),
          belowBarData: BarAreaData(
            show: true,
            color: Colors.white30,
          ),
        ),
      ],
      lineTouchData: const LineTouchData(enabled: true),
    );
  }

  LineChartData avgChart() {
    DateTime today = DateTime.now();
    DateTime sevenDaysAgo = today.subtract(const Duration(days: 7));

    List<BloodGlucoseItem> recentItems = widget.list.where((item) {
      DateTime? itemDate;

      try {
        itemDate = DateTime.parse(item.date);
      } catch (e) {
        return false;
      }

      return itemDate.isAfter(sevenDaysAgo) && itemDate.isBefore(today.add(const Duration(days: 1)));
    }).toList();

    double averageGlucose = 0;
    if (recentItems.isNotEmpty) {
      averageGlucose = recentItems.fold<double>(0, (sum, item) => sum + item.glucose) / recentItems.length;
    }

    return LineChartData(
      gridData: const FlGridData(
        show: true,
        drawVerticalLine: false,
      ),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: leftTitles,
            reservedSize: 40,
          ),
        ),
        rightTitles: const AxisTitles(),
        topTitles: const AxisTitles(),
      ),
      borderData: FlBorderData(
        show: false,
        border: Border.all(color: const Color(0xff37434d), width: 1),
      ),
      minX: 0,
      maxX: recentItems.length.toDouble() == 0 ? 0 : recentItems.length.toDouble() - 1,
      minY: 0,
      maxY: 0.3,
      lineBarsData: [
        LineChartBarData(
          spots: [
            ...recentItems.asMap().entries.map((entry) =>
                FlSpot(entry.key.toDouble(), averageGlucose < 0 ? 0 : averageGlucose),
            ),
          ],
          isCurved: true,
          color: Colors.white,
          barWidth: 5,
          isStrokeCapRound: true,
          dotData: const FlDotData(
            show: false,
          ),
          belowBarData: BarAreaData(show: true, color: Colors.white30),
        ),
      ],
    );
  }

  void _showCheckDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return CheckDialog(
          list: widget.list,
          onDeleteChecks: widget.onDeleteChecks,
        );
      },
    );
  }
}
