import 'package:flutter/material.dart';

// 다이얼로그 표시 여부 플래그
bool _isDialogShowing = false;

void showMessage(
    String title,
    String content,
    BuildContext context,
    VoidCallback? onConfirm,
    ) {
  // 다이얼로그 표시 중이면 호출 중단
  if (_isDialogShowing) return;

  // 다이얼로그 표시 상태 활성화
  _isDialogShowing = true;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () {
            // 다이얼로그가 닫기
            Navigator.of(context).pop();
            // 다이얼로그가 닫히면 상태 초기화
            _isDialogShowing = false;

            // 콜백 호출
            if (onConfirm != null) {
              onConfirm();
            }
          },
          child: const Text('확인'),
        ),
      ],
    ),
  ).then((_) {
    // then() : showMessage()의 작업이 완료되면 호출되는 메서드
    // 강제 종료 시에도 상태 초기화
    _isDialogShowing = false;
  });
}

/**
 * 작성자: 이상곤 (25.09.09)
 * 내용: 날짜 문자열(예: "2024-06-10")을 "yy.MM.dd" 형식의 짧은 날짜로 변환하는 함수
 */
String convertToShortDate(String formattedDate) {
  return "${formattedDate.substring(2, 4)}.${formattedDate.substring(5, 7)}.${formattedDate.substring(8, 10)}";
}