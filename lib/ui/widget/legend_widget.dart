import 'package:flutter/material.dart';

/// 개별 범례(색상 + 이름) 위젯
class LegendWidget extends StatelessWidget {
  const LegendWidget({
    super.key,
    required this.name,
    required this.color,
  });

  /// 범례 이름
  final String name;
  /// 범례 색상
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 색상 원형 표시
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
        const SizedBox(width: 6),
        // 범례 이름 텍스트
        Text(
          name,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

/// 여러 개의 범례를 가로로 나열하는 위젯
class LegendsListWidget extends StatelessWidget {
  const LegendsListWidget({
    super.key,
    required this.legends,
  });

  /// 범례 목록
  final List<Legend> legends;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16, // 범례 간 간격
      children: legends
          .map(
            (e) => LegendWidget(
          name: e.name,
          color: e.color,
        ),
      )
          .toList(),
    );
  }
}

/// 범례 데이터 클래스 (이름 + 색상)
class Legend {
  Legend(this.name, this.color);
  final String name;
  final Color color;
}