import 'package:get/get.dart';

import '../datasource/user_preference_helper.dart';

class UserController extends GetxController {
  bool editMode = false;

  final RxString _userName = "회원".obs;
  RxString get userName => _userName;

  final RxInt _userAge = 0.obs;
  RxInt get userAge => _userAge;

  final RxBool _userGender = false.obs;
  RxBool get userGender => _userGender;

  final RxInt _userHeight = 0.obs;
  RxInt get userHeight => _userHeight;

  void saveUserInfo(String userName, int userAge, bool userGender, int userHeight) async {
    await UserPreferenceHelper.saveUserName(userName);
    await UserPreferenceHelper.saveUserAge(userAge);
    await UserPreferenceHelper.saveUserGender(userGender);
    await UserPreferenceHelper.saveUserHeight(userHeight);

    loadUserInfo();
  }

  void loadUserInfo() async {
    _userName.value = await UserPreferenceHelper.loadUserName();
    _userAge.value = await UserPreferenceHelper.loadUserAge();
    _userGender.value = await UserPreferenceHelper.loadUserGender();
    _userHeight.value = await UserPreferenceHelper.loadUserHeight();
  }
}