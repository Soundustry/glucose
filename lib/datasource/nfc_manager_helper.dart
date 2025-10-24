import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/platform_tags.dart';

class NfcManagerHelper {
  static final NfcManagerHelper _instance = NfcManagerHelper._internal();
  factory NfcManagerHelper() => _instance;
  NfcManagerHelper._internal();

  // NFC 세션 상태 콜백
  void Function(double data)? onTagDiscovered;
  void Function(String errorMessage)? onError;

  // NFC 사용 가능 여부 확인
  Future<bool> checkNfcAvailability() async {
    return await NfcManager.instance.isAvailable();
  }

  // NFC 태그 읽기 세션 시작
  void startNfcSession({
    required void Function(double data) onDiscovered,
    required void Function(String errorMessage) onError,
  }) {
    onTagDiscovered = onDiscovered;
    this.onError = onError;

    NfcManager.instance.startSession(
        alertMessage: "NFC SCAN MESSAGE",
        onDiscovered: (NfcTag tag) async {
      try {
        debugPrint('NFC Tag Detected: ${tag.data}');

        final ndef = Ndef.from(tag);
        if (ndef == null || ndef.cachedMessage == null) {
          onError('NDEF 메시지가 없는 태그입니다.');
          return;
        }

        final messages = ndef.cachedMessage!;
        for (var record in messages.records) {
          if (record.payload.length > 10) {
            final char3 = String.fromCharCode(record.payload[3]);
            final char4 = String.fromCharCode(record.payload[4]);
            final char9 = String.fromCharCode(record.payload[9]);
            final char10 = String.fromCharCode(record.payload[10]);

            if (char3 == 'S' && char4 == 'T' && char9 == 'N' && char10 == 'D') {
              final hexString = String.fromCharCodes(
                record.payload.sublist(5, 9),
              );
              int glucoseData = int.parse(hexString, radix: 16);

              if (glucoseData & 0x8000 != 0) {
                glucoseData |= -0x10000; // 음수 처리
              }

              final fGlueData = (((glucoseData * (2.5 / 32768)) + 2.5 - 1.25) / 3500 * 1000000).abs();

              // List<double> numbers = [110.23, 109.22, 189.01, 132.11, 211.12, 190.21, 134.53];
              // int randomIndex = Random().nextInt(numbers.length);
              //
              // onDiscovered(numbers[randomIndex]);

              // onDiscovered(
              //   'Glucose Data (Signed 16-bit): $glucoseData\n'
              //       'Final Glucose Data: ${fGlueData.toStringAsFixed(2)} uA',
              // );

              onDiscovered((fGlueData * 100).round() / 100);

              if (Platform.isIOS) {
                stopNfcSession();
              }

              return;
            }
          }
        }
      } catch (e) {
        onError('오류 발생: ${e.toString()}');
      }
    });
  }

  // NFC 세션 중지
  void stopNfcSession() {
    NfcManager.instance.stopSession();
  }
}