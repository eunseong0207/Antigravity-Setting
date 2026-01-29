import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gaslighting/ui/weather/weather_screen.dart';
import 'package:flutter_gaslighting/ui/weather/weather_view_model.dart';
import 'package:flutter_gaslighting/data/model/weather_model.dart';
import 'package:mocktail/mocktail.dart'; // 만약 필요하다면

// ViewModel을 모킹하거나 AsyncValue를 강제로 주입하기 위해 사용
// 하지만 여기서는 간단하게 overrideWithValue를 사용하여 AsyncValue를 직접 주입하는 방식을 사용
// ViewModel 자체를 Mocking 하는 방법도 있지만, State 자체를 오버라이드 하는 것이 UI 테스트에선 더 직관적일 수 있음.
// 하지만 AsyncNotifierProvider는 overrideWith(NetworkViewModel.new) 형태로 해야 하므로,
// 여기서는 가장 간단하게 FutureProvider 등을 사용하는 것이 아니라 AsyncNotifier이므로,
// MockWeatherViewModel을 만들어서 override 하는 방식을 채택하거나,
// 단순하게 Repository를 Mocking해서 원하는 상태를 유도하는 것이 정석임.
// 여기서는 WeatherViewModelTests에서 이미 로직을 검증했으므로,
// UI 테스트에서는 그냥 Repository를 Mocking하고 완성된 상태를 내려주는게 깔끔함.

// 재사용이 어려울 수 있으므로 Mock 클래스 재정의
import 'package:flutter_gaslighting/data/repository/weather_repository.dart';

class MockWeatherRepository extends Mock implements WeatherRepository {}

void main() {
  late MockWeatherRepository mockRepository;

  setUp(() {
    mockRepository = MockWeatherRepository();
  });

  Widget createWeatherScreen() {
    return ProviderScope(
      overrides: [weatherRepositoryProvider.overrideWithValue(mockRepository)],
      child: const MaterialApp(home: WeatherScreen()),
    );
  }

  testWidgets('초기 로딩 시 CircularProgressIndicator가 보여야 한다', (tester) async {
    // Completer를 사용하여 Future를 수동으로 제어
    final completer = Completer<WeatherModel>();

    when(
      () => mockRepository.getWeather(
        latitude: any(named: 'latitude'),
        longitude: any(named: 'longitude'),
      ),
    ).thenAnswer((_) => completer.future);

    await tester.pumpWidget(createWeatherScreen());

    // 첫 프레임 렌더링 (로딩 상태)
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // 테스트 종료 전 Timer 정리 (Completer 완료)
    completer.complete(
      WeatherModel(
        latitude: 0,
        longitude: 0,
        generationtimeMs: 0,
        utcOffsetSeconds: 0,
        timezone: '',
        timezoneAbbreviation: '',
        elevation: 0,
        currentWeather: CurrentWeather(
          temperature: 0,
          windspeed: 0,
          winddirection: 0,
          weathercode: 0,
          isDay: 0,
          time: '',
        ),
      ),
    );
    await tester.pump(); // 완료 처리 반영
  });

  // 성공 케이스 테스트
  testWidgets('데이터 로드 성공 시 날씨 정보가 보여야 한다', (tester) async {
    final mockWeather = WeatherModel(
      latitude: 37.57,
      longitude: 126.98,
      generationtimeMs: 1.0,
      utcOffsetSeconds: 0,
      timezone: 'Asia/Seoul',
      timezoneAbbreviation: 'KST',
      elevation: 0,
      currentWeather: CurrentWeather(
        temperature: 25.0,
        windspeed: 10.0,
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

    await tester.pumpWidget(createWeatherScreen());

    // 비동기 작업 완료 대기
    await tester.pumpAndSettle();

    expect(find.text('25.0°C'), findsOneWidget);
    expect(find.text('풍속: 10.0 km/h'), findsOneWidget);
    expect(find.byIcon(Icons.cloud), findsOneWidget);
  });

  // 에러 케이스 테스트
  testWidgets('에러 발생 시 에러 메시지와 재시도 버튼이 보여야 한다', (tester) async {
    when(
      () => mockRepository.getWeather(
        latitude: any(named: 'latitude'),
        longitude: any(named: 'longitude'),
      ),
    ).thenThrow(Exception('API Error Occurred'));

    await tester.pumpWidget(createWeatherScreen());
    await tester.pumpAndSettle();

    // 정확한 텍스트 매칭 대신, 고정된 에러 메시지만 확인 (Exception 문자열 표현이 다를 수 있음)
    expect(find.textContaining('문제가 발생했습니다.'), findsOneWidget);
    expect(find.text('다시 시도'), findsOneWidget);
  });

  // 인터랙션 테스트
  testWidgets('새로고침 버튼 클릭 시 데이터를 다시 가져와야 한다', (tester) async {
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

    await tester.pumpWidget(createWeatherScreen());
    await tester.pumpAndSettle();

    // 초기 호출 확인 (1회)
    // verify(() => mockRepository.getWeather(
    //       latitude: any(named: 'latitude'),
    //       longitude: any(named: 'longitude'),
    //     )).called(1);
    // Mocktail은 verify 호출 시 카운트를 리셋하지 않으므로, 누적 횟수로 체크하거나
    // reset(mockRepository)를 해야 함. 여기서는 전체 호출 횟수가 2회가 되는지 확인하는게 안전.

    // 새로고침 버튼 찾기 및 클릭
    final refreshButton = find.byIcon(Icons.refresh);
    expect(refreshButton, findsOneWidget);

    await tester.tap(refreshButton);
    await tester.pump();

    // 총 2번 호출되었는지 확인
    verify(
      () => mockRepository.getWeather(
        latitude: any(named: 'latitude'),
        longitude: any(named: 'longitude'),
      ),
    ).called(2);
  });
}
