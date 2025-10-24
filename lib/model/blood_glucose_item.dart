class BloodGlucoseItem {
  final int? id; // id는 null일 수 있음 (DB에서 자동 생성됨)
  final int session;
  final String date;
  final String time;
  final double glucose;

  BloodGlucoseItem({
    this.id,
    required this.session,
    required this.date,
    required this.time,
    required this.glucose,
  });

  /// Map 데이터를 객체로 변환
  factory BloodGlucoseItem.fromMap(Map<String, dynamic> map) {
    return BloodGlucoseItem(
      id: map['id'] as int?,
      session: map['session'] as int,
      date: map['date'] as String,
      time: map['time'] as String,
      glucose: map['glucose'] as double,
    );
  }

  /// 객체를 Map 데이터로 변환
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'session': session,
      'date': date,
      'time': time,
      'glucose': glucose,
    };
  }
}