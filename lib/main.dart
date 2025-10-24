import 'package:glucose/ui/home_screen.dart';
import 'package:glucose/util/AppColors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';


/**
 * 작성자: 이상곤 (25.09.09)
 * 내용: 앱 시작 시점, 비동기 초기화 후 루트 위젯을 실행
 */
Future<void> main() async {
  // 플러터 엔진/프레임워크 초기화 (비동기 작업 전에 필요)
  WidgetsFlutterBinding.ensureInitialized();
  // 한국어(ko) 날짜/시간 로케일 데이터 초기화
  await initializeDateFormatting('ko', null);
  // 루트 위젯 실행
  runApp(const MyApp());
}

/**
 * 작성자: 이상곤 (25.09.09)
 * 내용: 앱의 루트 위젯. 전역 테마와 홈 화면을 구성한다.
 */
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 시스템 내비게이션 바 색상/밝기 등 시스템 UI 스타일 설정
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        systemNavigationBarDividerColor: AppColors.blackColor, //하단바 디바이더 색상
        systemNavigationBarColor: AppColors.blackColor,  //하단바 색상
        systemNavigationBarIconBrightness: Brightness.light, //하단바 아이콘 색상
      ),
    );
    
    // 앱 전역 설정(MaterialApp): 제목, 테마, 첫 화면 구성
    return MaterialApp(
      title: '무채혈 혈당 측정기',
      theme: ThemeData(
        // 머티리얼 3 기반 시드 컬러 테마 구성
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // 앱 시작 시 표시될 홈 화면
      home: const HomeScreen(),
    );
  }
}
