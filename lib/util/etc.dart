import 'package:intl/intl.dart';

/// 작성자: 이상곤
/// 내용: 날짜 문자열(예: "2024-06-10")을 "yy년 M월 d일" 형식으로 변환하는 함수
String formatDate(String date) {
  DateTime parsedDate = DateTime.parse(date);
  return DateFormat('yy년 M월 d일').format(parsedDate);
}

/// 작성자: 이상곤
/// 내용: 시간 문자열(예: "14:30")을 "오후 2시 30분" 형식(한국어)으로 변환하는 함수
String formatTime(String time) {
  DateTime parsedTime = DateFormat('HH:mm').parse(time);
  return DateFormat('a h시 m분', 'ko').format(parsedTime);
}