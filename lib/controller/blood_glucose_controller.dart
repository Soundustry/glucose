import 'dart:io';

import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/cupertino.dart';
import 'package:glucose/model/blood_glucose_item.dart';
import 'package:glucose/datasource/nfc_manager_helper.dart';
import 'package:get/get.dart';
import '../datasource/blood_glucose_db_helper.dart';
import '../util/message.dart';

class BloodGlucoseController extends GetxController {
  final NfcManagerHelper _nfcManagerHelper = NfcManagerHelper();

  final RxBool _isNfcOn = false.obs;
  RxBool get isNfcOn => _isNfcOn;

  final RxString _nfcStateMessage = "준비 중..".obs;
  RxString get nfcStateMessage => _nfcStateMessage;

  final RxString _currentBloodGlucose = "-".obs;
  RxString get currentBloodGlucose => _currentBloodGlucose;

  final RxString _fluctuatingGlucose = "-".obs;
  RxString get fluctuatingGlucose => _fluctuatingGlucose;

  final RxBool _fluctuatingState = false.obs;
  RxBool get fluctuatingState => _fluctuatingState;

  final dbHelper = BloodGlucoseDbHelper();

  final RxList<BloodGlucoseItem> _recentDataList = <BloodGlucoseItem>[].obs;
  RxList<BloodGlucoseItem> get recentDataList => _recentDataList;

  final RxList<BloodGlucoseItem> _allDataList = <BloodGlucoseItem>[].obs;
  RxList<BloodGlucoseItem> get allDataList => _allDataList;

  Future<void> loadRecentData() async {
    // 샘플 데이터 필요할 때 주석 제거 후 실행하면 추가
    // await dbHelper.insertRecord(0.24);
    // await dbHelper.insertRecord(0.23);
    // await dbHelper.insertRecord(0.22);
    // await dbHelper.insertRecord(0.04);
    // await dbHelper.insertRecord(0.12);
    _recentDataList.value = await dbHelper.getRecentRecords();

    for (var item in _recentDataList.value) {
      print('ID: ${item.id}, Session: ${item.session}, Date: ${item.date}, Time: ${item.time} Blood Sugar: ${item.glucose}');
    }
  }

  Future<void> loadAllRecentData() async {
    _allDataList.value = await dbHelper.getAllRecords();
  }

  Future<void> insertData(double data) async {
    await dbHelper.insertRecord(data);
  }

  void checkNfcAvailability(BuildContext context) async {
    final isAvailable = await _nfcManagerHelper.checkNfcAvailability();

    _isNfcOn.value = isAvailable;
    _nfcStateMessage.value = isAvailable ? 'NFC를 사용할 수 있습니다.' : 'NFC를 사용할 수 없습니다.';

    if (!isAvailable) {
      showMessage(
          'NFC 사용 불가',
          '기기가 NFC가 꺼져 있습니다. 설정에서 NFC를 활성화해주세요.',
          context,
              () async {
            if (Platform.isIOS) {

            } else {
              const AndroidIntent intent = AndroidIntent(
                action: 'android.settings.NFC_SETTINGS',
              );
              await intent.launch();
            }
          }
      );
    } else {
      if (Platform.isAndroid) {
        startNfcReading(context);
      }
    }
  }

  void startNfcReading(BuildContext context) async {
    _nfcManagerHelper.startNfcSession(
      onDiscovered: (glucose) async {
        if (glucose < 0) {
          showMessage('혈당 수치 오류', '혈당 수치가 ${glucose}입니다.', context, () {});
        } else {
          _currentBloodGlucose.value = glucose.toString();

          final lastItem = await dbHelper.getLastRecords();

          if (lastItem != null) {
            _fluctuatingState.value = glucose > lastItem.glucose ? true : false;
            _fluctuatingGlucose.value = (glucose - lastItem.glucose).abs().toStringAsFixed(2);
          }

          await insertData(glucose);
          loadRecentData();
          loadAllRecentData();
        }
      },
      onError: (errorMessage) {
        showMessage('NFC 오류', errorMessage, context, () {});
      },
    );
  }

  void deleteAll() async {
    await dbHelper.deleteAllRecords();
    loadRecentData();
    loadAllRecentData();
  }

  void deleteChecks(List<BloodGlucoseItem> list) async {
    await dbHelper.deleteChecks(list);
    loadRecentData();
    loadAllRecentData();
  }
}