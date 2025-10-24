import 'package:glucose/model/blood_glucose_item.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';

import '../../util/AppColors.dart';
import '../../util/message.dart';
import 'legend_widget.dart';

/// 최근 혈당 데이터 차트 위젯
class RecentDataChart extends StatelessWidget {
  const RecentDataChart({
    super.key,
    required this.list,
  });

  final List<BloodGlucoseItem> list;

  // 색상 상수 정의
  static const contentColor = AppColors.white;
  static const veryGoodColor = AppColors.veryGood;
  static const goodColor = AppColors.good;
  static const badColor = AppColors.bad;
  static const veryBadColor = AppColors.veryBad;

  /// 하단 X축 타이틀 위젯 생성
  Widget bottomTitles(double value, TitleMeta meta, List<BloodGlucoseItem> list) {
    final style = const TextStyle(fontSize: 12, color: Colors.white70);
    final int idx = value.toInt();

    // 인덱스 범위 체크
    if (idx < 0 || idx >= list.length) {
      return SideTitleWidget(
        axisSide: meta.axisSide,
        child: Text('', style: style, textAlign: TextAlign.center),
      );
    }

    // 날짜가 "N/A"인 경우 빈 문자열 반환
    if (list[idx].date == "N/A") {
      return SideTitleWidget(
        axisSide: meta.axisSide,
        child: Text('', style: style, textAlign: TextAlign.center),
      );
    }

    // 날짜와 시간 표시
    final text = '${convertToShortDate(list[idx].date)}\n${list[idx].time}';
    return SideTitleWidget(
      axisSide: meta.axisSide,
      child: Text(text, style: style, textAlign: TextAlign.center),
    );
  }

  /// 좌측 Y축 타이틀 위젯 생성
  Widget leftTitles(double value, TitleMeta meta) {
    final style = const TextStyle(fontSize: 12, color: Colors.white70);

    // 0.1, 0.15, 0.2, 0.25 값에만 타이틀 표시
    final rounded = (value * 100).roundToDouble() / 100;
    final showValues = {0.1, 0.15, 0.2, 0.25};
    final text = showValues.contains(rounded) ? value.toStringAsFixed(2) : '';

    return SideTitleWidget(
      axisSide: meta.axisSide,
      child: Text(text, style: style, textAlign: TextAlign.right),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: HexColor('#212123'),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 범례 위젯
          LegendsListWidget(
            legends: [
              Legend('매우 좋음', veryGoodColor),
              Legend('좋음', goodColor),
              Legend('나쁨', badColor),
              Legend('매우 나쁨', veryBadColor),
            ],
          ),
          const SizedBox(height: 16),
          AspectRatio(
            aspectRatio: 1.25,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: leftTitles,
                      reservedSize: 40, // Y축 여백
                    ),
                  ),
                  rightTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) => bottomTitles(value, meta, list),
                      reservedSize: 48, // X축 여백
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  enabled: false, // 터치 비활성화
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (group) => Colors.transparent,
                    tooltipPadding: EdgeInsets.zero,
                    tooltipMargin: 2,
                    getTooltipItem: (
                      BarChartGroupData group,
                      int groupIndex,
                      BarChartRodData rod,
                      int rodIndex,
                    ) {
                      // 툴팁에 값 표시
                      return BarTooltipItem(
                        rod.toY != -1 ? rod.toY.toString() : '',
                        const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
                borderData: FlBorderData(show: false), // 테두리 없음
                gridData: FlGridData(
                  show: true, // 격자선 표시
                  drawHorizontalLine: true, // 수평선 활성화
                  drawVerticalLine: true, // 수직선 활성화
                  horizontalInterval: 50, // 수평선 간격 (실제 데이터에 맞게 조정 필요)
                  verticalInterval: 1, // 수직선 간격
                  getDrawingHorizontalLine: (value) => const FlLine(
                    color: Colors.white24,
                    strokeWidth: 1,
                    dashArray: [5, 5], // 점선 패턴
                  ),
                  getDrawingVerticalLine: (value) => const FlLine(
                    color: Colors.white24,
                    strokeWidth: 1,
                    dashArray: [5, 5], // 점선 패턴
                  ),
                ),
                // 바 차트 데이터 그룹 생성
                barGroups: List.generate(
                  list.length,
                  (i) => generateGroupData(i, list[i].glucose),
                ),
                maxY: 0.3, // Y축 최대값
                minY: 0,   // Y축 최소값
                // 기준선(수평선) 추가
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: 0.1,
                      color: veryGoodColor,
                      strokeWidth: 1.5,
                      dashArray: [20, 3],
                    ),
                    HorizontalLine(
                      y: 0.15,
                      color: goodColor,
                      strokeWidth: 1.5,
                      dashArray: [20, 3],
                    ),
                    HorizontalLine(
                      y: 0.2,
                      color: badColor,
                      strokeWidth: 1.5,
                      dashArray: [20, 3],
                    ),
                    HorizontalLine(
                      y: 0.25,
                      color: veryBadColor,
                      strokeWidth: 1.5,
                      dashArray: [20, 3],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 바 차트 그룹 데이터 생성 함수
  BarChartGroupData generateGroupData(int x, double glucose) {
    Color barColor;

    // 혈당값에 따라 색상 결정
    if (glucose > 0.270) {
      barColor = AppColors.veryBad.withOpacity(0.7);
    } else if (glucose > 0.210) {
      barColor = AppColors.bad.withOpacity(0.7);
    } else if (glucose > 0.150) {
      barColor = AppColors.good.withOpacity(0.7);
    } else {
      barColor = AppColors.veryGood.withOpacity(0.7);
    }

    return BarChartGroupData(
      x: x,
      groupVertically: true,
      barRods: [
        BarChartRodData(
          fromY: 0,
          toY: glucose,
          color: barColor,
          width: 10,
        ),
      ],
      showingTooltipIndicators: const [0],
    );
  }
}
