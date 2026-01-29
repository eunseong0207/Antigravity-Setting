import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gaslighting/data/model/weather_model.dart';
import 'package:flutter_gaslighting/data/repository/weather_repository.dart';
import 'package:flutter_gaslighting/ui/weather/weather_view_model.dart';

// Mock Repository
class MockWeatherRepository extends Mock implements WeatherRepository {}

// Mock WeatherModel
class MockWeatherModel extends Mock implements WeatherModel {}

void main() {
  late MockWeatherRepository mockRepository;
  late ProviderContainer container;

  setUp(() {
    mockRepository = MockWeatherRepository();

    // ProviderContainer 생성 시 Repository를 Mock으로 대체
    container = ProviderContainer(
      overrides: [weatherRepositoryProvider.overrideWithValue(mockRepository)],
    );
    addTearDown(container.dispose);
  });

  group('WeatherViewModel Test', () {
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

    test('초기 상태 build() 실행 시 데이터를 정상적으로 가져와야 한다', () async {
      // Repository 동작 설정
      when(
        () => mockRepository.getWeather(
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        ),
      ).thenAnswer((_) async => mockWeather);

      // ViewModel 구독 (build 실행됨)
      container.listen(weatherViewModelProvider, (previous, next) {});

      // 초기 상태는 Loading일 수 있음 (AsyncNotifier 특성상 build 완료 대기 필요)
      // AsyncValue.guard 때문에 내부적으로 비동기 처리됨.
      // read를 통해 현재 상태 확인 및 Future 완료 대기

      final future = container.read(weatherViewModelProvider.future);
      final result = await future;

      expect(result, mockWeather);
      verify(
        () => mockRepository.getWeather(
          latitude: 37.57, // ViewModel 내부 고정값
          longitude: 126.98,
        ),
      ).called(1);
    });

    test('refresh 함수 호출 시 데이터를 다시 가져와야 한다', () async {
      // Repository 동작 설정
      when(
        () => mockRepository.getWeather(
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        ),
      ).thenAnswer((_) async => mockWeather);

      // 처음 로드
      await container.read(weatherViewModelProvider.future);

      // refresh
      await container.read(weatherViewModelProvider.notifier).refresh();

      // 두 번 호출되었는지 확인 (초기 로드 1회 + Refresh 1회)
      verify(
        () => mockRepository.getWeather(latitude: 37.57, longitude: 126.98),
      ).called(2);
    });

    test('API 에러 발생 시 AsyncError 상태가 되어야 한다', () async {
      // 1. 초기 로드는 성공하도록 설정
      when(
        () => mockRepository.getWeather(
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        ),
      ).thenAnswer((_) async => mockWeather);

      // 2. 초기 상태 로드 완료 대기
      await container.read(weatherViewModelProvider.future);

      // 3. 리프레시 시 에러가 발생하도록 설정 변경
      when(
        () => mockRepository.getWeather(
          latitude: any(named: 'latitude'),
          longitude: any(named: 'longitude'),
        ),
      ).thenAnswer((_) async => throw Exception('API Error'));

      // 4. 리프레시 호출 (에러 발생 예상)
      try {
        await container.read(weatherViewModelProvider.notifier).refresh();
      } catch (e) {
        // refresh는 내부적으로 AsyncValue.guard를 사용하므로 에러를 던지지 않음 (state에 저장됨)
        // 하지만 AsyncValue.guard 구현 버전에 따라 throw 될 수도 있음.
      }

      // 5. 상태 확인
      final state = container.read(weatherViewModelProvider);
      expect(state, isA<AsyncError>());
    });
  });
}
