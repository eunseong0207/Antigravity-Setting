import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_gaslighting/data/repository/weather_repository.dart';
import 'package:flutter_gaslighting/data/model/weather_model.dart';
import 'dart:convert';

// Mock http.Client
class MockClient extends Mock implements http.Client {}

void main() {
  late MockClient mockClient;
  late WeatherRepositoryImpl weatherRepository;

  setUp(() {
    mockClient = MockClient();
    weatherRepository = WeatherRepositoryImpl(client: mockClient);
    registerFallbackValue(Uri()); // Uri 타입에 대한 fallback 등록
  });

  group('WeatherRepository Test', () {
    const latitude = 37.5;
    const longitude = 127.0;
    final successBody = jsonEncode({
      'latitude': 37.5,
      'longitude': 127.0,
      'generationtime_ms': 1.23,
      'utc_offset_seconds': 32400,
      'timezone': 'Asia/Seoul',
      'timezone_abbreviation': 'KST',
      'elevation': 30.0,
      'current_weather': {
        'temperature': 20.5,
        'windspeed': 5.5,
        'winddirection': 180.0,
        'weathercode': 1,
        'is_day': 1,
        'time': '2023-10-27T10:00',
      },
    });

    test('getWeather가 성공 시 WeatherModel을 반환해야 한다 (200 OK)', () async {
      // API 호출 시 200 OK와 JSON 응답을 반환하도록 설정
      when(
        () => mockClient.get(any()),
      ).thenAnswer((_) async => http.Response(successBody, 200));

      final result = await weatherRepository.getWeather(
        latitude: latitude,
        longitude: longitude,
      );

      expect(result, isA<WeatherModel>());
      expect(result.latitude, 37.5);
      expect(result.currentWeather.temperature, 20.5);

      // 호출된 URL 검증 (선택적)
      verify(() => mockClient.get(any())).called(1);
    });

    test('getWeather가 실패 시 Exception을 던져야 한다 (Non-200)', () async {
      // API 호출 시 404 에러를 반환하도록 설정
      when(
        () => mockClient.get(any()),
      ).thenAnswer((_) async => http.Response('Not Found', 404));

      expect(
        () async => await weatherRepository.getWeather(
          latitude: latitude,
          longitude: longitude,
        ),
        throwsException,
      );
    });

    test('getWeather가 네트워크 에러 시 Exception을 던져야 한다', () async {
      // API 호출 시 예외 발생하도록 설정
      when(() => mockClient.get(any())).thenThrow(Exception('Network Error'));

      expect(
        () async => await weatherRepository.getWeather(
          latitude: latitude,
          longitude: longitude,
        ),
        throwsException,
      );
    });
  });
}
