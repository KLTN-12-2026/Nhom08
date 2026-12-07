import 'package:bloc/bloc.dart';
import 'package:camera/camera.dart';
import 'package:equatable/equatable.dart';
import 'package:trove/core/utils/error_message_helper.dart';

part 'camera_event.dart';
part 'camera_state.dart';

class LocketCameraBloc extends Bloc<LocketCameraEvent, LocketCameraState> {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];

  LocketCameraBloc() : super(const LocketCameraInitial()) {
    on<LocketCameraInitialized>(_onInitialized);
    on<LocketCameraSwitched>(_onSwitched);
    on<LocketCameraCaptured>(_onCaptured);
    on<LocketCameraShotRemoved>(_onShotRemoved);
    on<LocketCameraCanceled>(_onCanceled);
    on<LocketCameraDisposed>(_onDisposed);
  }

  CameraController? get controller => _controller;
  List<CameraDescription> get cameras => _cameras;
  bool get isFront => state.isFront;
  List<XFile> get shots => state.shots;

  Future<void> _onInitialized(
    LocketCameraInitialized event,
    Emitter<LocketCameraState> emit,
  ) async {
    emit(const LocketCameraLoading());
    try {
      _cameras = await availableCameras();

      // Tìm camera sau (back camera) làm mặc định
      final back = _cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras
            .first, // Fallback về camera đầu tiên nếu không có back camera
      );

      final isBack = back.lensDirection == CameraLensDirection.back;
      await _startController(back, isFront: !isBack);
      emit(LocketCameraReady(
        controller: _controller!,
        cameras: _cameras,
        isFront: !isBack,
        shots: const [],
      ));
    } catch (e) {
      emit(LocketCameraError(ErrorMessageHelper.getFriendlyMessage(e)));
    }
  }

  Future<void> _onSwitched(
    LocketCameraSwitched event,
    Emitter<LocketCameraState> emit,
  ) async {
    final current = state;
    if (current is! LocketCameraReady) return;

    emit(LocketCameraLoading());
    try {
      final target = current.isFront
          ? _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.back,
              orElse: () => _cameras.first,
            )
          : _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.front,
              orElse: () => _cameras.first,
            );

      final isTargetFront = target.lensDirection == CameraLensDirection.front;

      // Dispose old controller safely
      try {
        if (_controller != null) {
          final oldController = _controller;
          _controller = null; // Set null trước để tránh race condition

          if (oldController != null && oldController.value.isInitialized) {
            // Thêm delay nhỏ để đảm bảo các observer đã được cleanup
            await Future.delayed(const Duration(milliseconds: 100));
            try {
              await oldController.dispose();
            } catch (e) {
              print('⚠️ Error disposing camera during switch: $e');
            }
          }
        }
      } catch (e) {
        print('⚠️ Error disposing camera during switch: $e');
        _controller = null;
      }

      await _startController(target, isFront: isTargetFront);

      emit(current.copyWith(
        controller: _controller!,
        isFront: isTargetFront,
      ));
    } catch (e) {
      emit(LocketCameraError(ErrorMessageHelper.getFriendlyMessage(e)));
      emit(current);
    }
  }

  Future<void> _onCaptured(
    LocketCameraCaptured event,
    Emitter<LocketCameraState> emit,
  ) async {
    final current = state;
    if (current is! LocketCameraReady) return;

    if (current.shots.length >= 3) {
      emit(const LocketCameraError('Bạn chỉ có thể chụp tối đa 3 ảnh'));
      emit(current);
      return;
    }

    emit(LocketCameraCapturing.from(current));

    try {
      if (_controller == null || !_controller!.value.isInitialized) {
        throw Exception('Camera chưa sẵn sàng');
      }

      final file = await _controller!.takePicture();
      final newShots = [...current.shots, file];

      emit(current.copyWith(shots: newShots));
    } catch (e) {
      emit(LocketCameraError(ErrorMessageHelper.getFriendlyMessage(e)));
      emit(current);
    }
  }

  void _onShotRemoved(
    LocketCameraShotRemoved event,
    Emitter<LocketCameraState> emit,
  ) {
    final current = state;
    if (current is! LocketCameraReady) return;

    final newShots = List<XFile>.from(current.shots)..removeAt(event.index);
    emit(current.copyWith(shots: newShots));
  }

  void _onCanceled(
    LocketCameraCanceled event,
    Emitter<LocketCameraState> emit,
  ) {
    final current = state;
    if (current is! LocketCameraReady) return;

    emit(current.copyWith(shots: const []));
    // Re-initialize camera
    // add(const LocketCameraInitialized());
  }

  Future<void> _onDisposed(
    LocketCameraDisposed event,
    Emitter<LocketCameraState> emit,
  ) async {
    try {
      if (_controller != null) {
        final controller = _controller;
        _controller = null; // Set null trước để tránh race condition

        if (controller != null && controller.value.isInitialized) {
          // Thêm delay nhỏ để đảm bảo các observer đã được cleanup
          await Future.delayed(const Duration(milliseconds: 100));
          try {
            await controller.dispose();
          } catch (e) {
            // Ignore errors during dispose to prevent crashes
            print('⚠️ Error disposing camera controller: $e');
          }
        }
      }
    } catch (e) {
      // Ignore errors during dispose to prevent crashes
      print('⚠️ Error disposing camera: $e');
      _controller = null;
    }
  }

  Future<void> _startController(
    CameraDescription description, {
    required bool isFront,
  }) async {
    final ctrl = CameraController(
      description,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    await ctrl.initialize();

    // Tắt flash cho camera trước (front camera không có flash)
    if (isFront || description.lensDirection == CameraLensDirection.front) {
      await ctrl.setFlashMode(FlashMode.off);
    }

    _controller = ctrl;
  }

  @override
  Future<void> close() async {
    try {
      if (_controller != null) {
        final controller = _controller;
        _controller = null; // Set null trước để tránh race condition

        if (controller != null && controller.value.isInitialized) {
          // Thêm delay nhỏ để đảm bảo các observer đã được cleanup
          await Future.delayed(const Duration(milliseconds: 100));
          try {
            await controller.dispose();
          } catch (e) {
            // Ignore errors during close to prevent crashes
            print('⚠️ Error disposing camera controller in close: $e');
          }
        }
      }
    } catch (e) {
      // Ignore errors during close to prevent crashes
      print('⚠️ Error closing camera bloc: $e');
      _controller = null;
    }
    return super.close();
  }
}
