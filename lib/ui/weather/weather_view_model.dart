import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/model/weather_model.dart';
import '../../data/repository/weather_repository.dart';

// Repository Provider
final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  return WeatherRepositoryImpl();
});

// ViewModel Provider
final weatherViewModelProvider =
    AsyncNotifierProvider<WeatherViewModel, WeatherModel>(WeatherViewModel.new);

class WeatherViewModel extends AsyncNotifier<WeatherModel> {
  late final WeatherRepository _repository;

  @override
  Future<WeatherModel> build() async {
    _repository = ref.read(weatherRepositoryProvider);
    return _fetchWeather();
  }

  Future<WeatherModel> _fetchWeather() async {
    // 서울 위경도 고정
    const double latitude = 37.57;
    const double longitude = 126.98;
    return _repository.getWeather(latitude: latitude, longitude: longitude);
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchWeather());
  }
}
