import 'dart:io';
import 'package:glucose/controller/user_controller.dart';
import 'package:glucose/ui/widget/fl_line_chart.dart';
import 'package:glucose/ui/widget/recent_data_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import '../controller/blood_glucose_controller.dart';
import '../util/AppColors.dart';

// 홈 화면 위젯
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// 홈 화면의 상태 클래스
class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  // 사용자 정보 컨트롤러
  final UserController _userController = Get.put(UserController());
  // 혈당 정보 컨트롤러
  final BloodGlucoseController _bloodGlucoseController = Get.put(BloodGlucoseController());
  // 사용자 정보 확장 여부 상태
  final RxBool _isUserInfoExpanded = false.obs;

  @override
  void initState() {
    super.initState();
    // 앱 생명주기 관찰자 등록
    WidgetsBinding.instance.addObserver(this);
    // 프레임이 그려진 후 초기 데이터 로드
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      _bloodGlucoseController.checkNfcAvailability(context); // NFC 사용 가능 여부 확인
      _userController.loadUserInfo(); // 사용자 정보 로드
      await _bloodGlucoseController.loadRecentData(); // 최근 혈당 데이터 로드
      await _bloodGlucoseController.loadAllRecentData(); // 전체 혈당 데이터 로드
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // 앱이 다시 활성화될 때 NFC 상태 재확인
    if (state == AppLifecycleState.resumed) {
      _bloodGlucoseController.checkNfcAvailability(context);
    }
  }

  @override
  void dispose() {
    // 앱 생명주기 관찰 해제
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // 사용자 정보 수정 다이얼로그 표시 함수
  void _showEditDialog(BuildContext context) {
    final nameController = TextEditingController(text: _userController.userName.value);
    final ageController = TextEditingController(text: _userController.userAge.value.toString());
    final heightController = TextEditingController(text: _userController.userHeight.value.toString());
    final RxBool isMale = _userController.userGender.value.obs;

    showDialog(
      context: context,
      builder: (context) => Obx(() => AlertDialog(
        title: const Text("사용자 정보 수정"),
        content: SingleChildScrollView(
          child: SizedBox(
            width: MediaQuery.of(context).size.width * 0.8,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 이름 입력 필드
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "이름"),
                ),
                // 나이 입력 필드
                TextField(
                  controller: ageController,
                  decoration: const InputDecoration(labelText: "나이"),
                  keyboardType: TextInputType.number,
                ),
                // 성별 선택 라디오 버튼
                Row(
                  children: [
                    const Text("성별:", style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Row(
                      children: [
                        Radio<bool>(
                          value: true,
                          groupValue: isMale.value,
                          onChanged: (value) {
                            isMale.value = value ?? true;
                          },
                        ),
                        const Text("남성"),
                      ],
                    ),
                    Row(
                      children: [
                        Radio<bool>(
                          value: false,
                          groupValue: isMale.value,
                          onChanged: (value) {
                            isMale.value = value ?? false;
                          },
                        ),
                        const Text("여성"),
                      ],
                    ),
                  ],
                ),
                // 키 입력 필드
                TextField(
                  controller: heightController,
                  decoration: const InputDecoration(labelText: "키 (cm)"),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
        ),
        actions: [
          // 취소 버튼
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("취소", style: TextStyle(color: Colors.black87, fontSize: 16),),
          ),
          // 확인 버튼
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: Colors.black87, // 배경색 설정
              foregroundColor: Colors.white, // 텍스트 색상
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20), // 둥근 테두리
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12), // 패딩
            ),
            onPressed: () {
              // 입력값 저장
              _userController.saveUserInfo(
                nameController.text,
                int.tryParse(ageController.text) ?? 1,
                isMale.value,
                int.tryParse(heightController.text) ?? 1,
              );
              Navigator.of(context).pop();
            },
            child: const Text("확인", style: TextStyle(color: Colors.white, fontSize: 16),),
          ),
        ],
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 메인 빌드 함수
    return Obx(()  => Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(top: 32, bottom: 56),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 상단 사용자 정보 및 실시간 혈당
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _buildUserInfoSection(context), // 사용자 정보 섹션
                      const SizedBox(height: 56),
                      _buildCurrentBloodGlucose(), // 실시간 혈당 섹션
                      const SizedBox(height: 56),
                    ],
                  ),
                ),
                // 최근 혈당 데이터 차트
                _bloodGlucoseController.recentDataList.isNotEmpty
                    ? RecentDataChart(list: _bloodGlucoseController.recentDataList)
                    : const Text(''),
                const SizedBox(height: 56),
                // 전체 혈당 데이터 라인 차트
                FlLineChart(
                  list: _bloodGlucoseController.allDataList,
                  onDeleteAll: _bloodGlucoseController.deleteAll,
                  onDeleteChecks: (selectedItems) {
                    _bloodGlucoseController.deleteChecks(selectedItems);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    ),);
  }

  // 실시간 혈당 측정 결과 위젯
  Widget _buildCurrentBloodGlucose() {
    return  Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 타이틀
              const Text('실시간 측정 결과', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22),),
              // iOS에서 NFC가 켜져 있을 때만 측정 시작 버튼 노출
              if (Platform.isIOS && _bloodGlucoseController.isNfcOn.value)
              ElevatedButton(
                onPressed: () => _bloodGlucoseController.startNfcReading(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: HexColor('#212123'),
                  elevation: 0,
                  side: BorderSide(
                    color: HexColor('#EDC25C').withOpacity(1), // 테두리 색상
                    width: 1, // 테두리 두께
                  ),
                ),
                child: Text('측정 시작',
                  style: TextStyle(
                    color: HexColor('#FFFFFF'),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        // 혈당 결과 카드
        Container(
          width: MediaQuery.of(context).size.width,
          margin: const EdgeInsets.only(top: 20),
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            color: HexColor('#212123'), // 카드 배경색
            // color: HexColor('#000000'), // 카드 배경색
            borderRadius: BorderRadius.circular(20), // 둥근 모서리
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(4, 4), // 그림자의 방향
              ),
            ],
          ),
          // 혈당 값이 있을 때와 없을 때 분기
          child: _bloodGlucoseController.currentBloodGlucose.value != '-'
              ? Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // 현재 혈당 값 표시
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _bloodGlucoseController.currentBloodGlucose.value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const Text(
                    'uA',
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              // 혈당 변동 값이 있을 때 표시
              if (_bloodGlucoseController.fluctuatingGlucose.value != "-")
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _bloodGlucoseController.fluctuatingGlucose.value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Icon(
                    _bloodGlucoseController.fluctuatingState.value ? CupertinoIcons.arrow_up : CupertinoIcons.arrow_down,
                    size: 24,
                    color: _bloodGlucoseController.fluctuatingState.value ? AppColors.veryBad : AppColors.veryGood,
                  )
                ],
              ),
            ],
          )
              // 혈당 값이 없을 때 메시지 표시
              : Center(
            child: Text(
              _bloodGlucoseController.nfcStateMessage.value,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          )
        ),
      ],
    );
  }

  // 사용자 정보 섹션 위젯
  Widget _buildUserInfoSection(BuildContext context) {
    return Obx(() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 사용자 정보 요약(이름, 인사말) 및 확장/축소 아이콘
        GestureDetector(
          onTap: () => _isUserInfoExpanded.toggle(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const SizedBox(width: 12,),
                  Text(
                    _userController.userName.value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    "님 안녕하세요.",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Icon(
                _isUserInfoExpanded.value
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: Colors.white70,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // 사용자 정보 상세(확장 시)
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          height: _isUserInfoExpanded.value ? null : 0,
          child: _isUserInfoExpanded.value
              ? Container(
            decoration: BoxDecoration(
              color: HexColor('#2C2C2E'),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 상단 타이틀 및 수정 아이콘
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "사용자 정보",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _showEditDialog(context),
                      child: const Icon(
                        Icons.edit,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const Divider(
                  color: Colors.white24,
                  thickness: 1,
                  height: 24,
                ),
                // 사용자 정보 항목들
                _buildUserInfoRow(Icons.person, "이름", _userController.userName.value),
                _buildUserInfoRow(Icons.calendar_today, "나이", "${_userController.userAge.value} 세"),
                _buildUserInfoRow(Icons.male, "성별", _userController.userGender.value ? "남성" : "여성"),
                _buildUserInfoRow(Icons.height, "키", "${_userController.userHeight.value} cm"),
              ],
            ),
          )
              : const SizedBox.shrink(),
        ),
      ],
    ));
  }

  // 사용자 정보 한 줄 표시 위젯
  Widget _buildUserInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.white70,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}