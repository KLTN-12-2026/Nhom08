part of 'api_mode_bloc.dart';

/// Base event cho ApiModeBloc
abstract class ApiModeEvent {
  const ApiModeEvent();
}

/// Event để khởi tạo API mode từ SharedPreferences hoặc detect từ URL
class ApiModeInitialize extends ApiModeEvent {
  const ApiModeInitialize();
}

/// Event để switch giữa các API modes (production → dev → local → production)
class ApiModeSwitch extends ApiModeEvent {
  const ApiModeSwitch();
}

/// Event để detect API mode từ base URL
class ApiModeDetectFromUrl extends ApiModeEvent {
  final String baseUrl;

  const ApiModeDetectFromUrl(this.baseUrl);
}








