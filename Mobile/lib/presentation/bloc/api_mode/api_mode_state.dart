part of 'api_mode_bloc.dart';

/// Base state cho ApiModeBloc
abstract class ApiModeState {
  final ApiMode currentMode;
  final String baseUrl;

  const ApiModeState({
    required this.currentMode,
    required this.baseUrl,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ApiModeState &&
        other.currentMode == currentMode &&
        other.baseUrl == baseUrl;
  }

  @override
  int get hashCode => Object.hash(currentMode, baseUrl);
}

/// State khi bloc chưa được khởi tạo
class ApiModeInitial extends ApiModeState {
  const ApiModeInitial({
    required super.currentMode,
    required super.baseUrl,
  });
}

/// State khi API mode đã được load thành công
class ApiModeLoaded extends ApiModeState {
  const ApiModeLoaded({
    required super.currentMode,
    required super.baseUrl,
  });
}

/// State khi có lỗi xảy ra
class ApiModeError extends ApiModeState {
  final String message;

  const ApiModeError({
    required super.currentMode,
    required super.baseUrl,
    required this.message,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ApiModeError &&
        other.currentMode == currentMode &&
        other.baseUrl == baseUrl &&
        other.message == message;
  }

  @override
  int get hashCode => Object.hash(currentMode, baseUrl, message);
}








