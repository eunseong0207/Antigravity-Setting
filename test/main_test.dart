import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gaslighting/main.dart';
import 'package:flutter_gaslighting/data/repository/weather_repository.dart';
import 'package:flutter_gaslighting/ui/weather/weather_view_model.dart';
import 'package:flutter_gaslighting/data/model/weather_model.dart';
import 'package:mocktail/mocktail.dart';

class MockWeatherRepository extends Mock implements WeatherRepository {}

void main() {
  testWidgets('MyApp이 정상적으로 렌더링되어야 한다', (tester) async {
    final mockRepository = MockWeatherRepository();

    // 초기 로딩 성공 시나리오 설정
    final mockWeather = WeatherModel(
      latitude: 37.57,
      longitude: 126.98,
      generationtimeMs: 1.0,
      utcOffsetSeconds: 0,
      timezone: 'Asia/Seoul',
      timezoneAbbreviation: 'KST',
      elevation: 0,
      currentWeather: CurrentWeather(
        temperature: 20.0,
        windspeed: 5.0,
        winddirection: 0,
        weathercode: 0,
        isDay: 1,
        time: 'now',
      ),
    );

    when(
      () => mockRepository.getWeather(
        latitude: any(named: 'latitude'),
        longitude: any(named: 'longitude'),
      ),
    ).thenAnswer((_) async => mockWeather);

    // MyApp은 ProviderScope를 내부적으로 가지고 있지 않으므로 (main함수에 있음)
    // 테스트 시에는 ProviderScope로 감싸줘야 함.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          weatherRepositoryProvider.overrideWithValue(mockRepository),
        ],
        child: const MyApp(),
      ),
    );

    // 렌더링 대기
    await tester.pumpAndSettle();

    // 타이틀 확인 등 기본적인 렌더링 검증
    expect(
      find.text('날씨 앱'),
      findsNothing,
    ); // AppBar title이 아님, MaterialApp title임 (보이지 않음)
    // WeatherScreen이 떴는지 확인
    expect(find.text('현재 날씨'), findsOneWidget); // AppBar Title
  });
}
