part of 'camera_bloc.dart';

sealed class LocketCameraState extends Equatable {
  final bool isFront;
  final List<XFile> shots;

  const LocketCameraState({
    this.isFront = true,
    this.shots = const [],
  });

  @override
  List<Object?> get props => [isFront, shots];
}

class LocketCameraInitial extends LocketCameraState {
  const LocketCameraInitial();
}

class LocketCameraLoading extends LocketCameraState {
  const LocketCameraLoading();
}

class LocketCameraReady extends LocketCameraState {
  final CameraController controller;
  final List<CameraDescription> cameras;

  const LocketCameraReady({
    required this.controller,
    required this.cameras,
    required super.isFront,
    required super.shots,
  });

  LocketCameraReady copyWith({
    CameraController? controller,
    List<CameraDescription>? cameras,
    bool? isFront,
    List<XFile>? shots,
  }) {
    return LocketCameraReady(
      controller: controller ?? this.controller,
      cameras: cameras ?? this.cameras,
      isFront: isFront ?? this.isFront,
      shots: shots ?? this.shots,
    );
  }

  @override
  List<Object?> get props => [controller, cameras, isFront, shots];
}

class LocketCameraCapturing extends LocketCameraState {
  final CameraController controller;
  final List<CameraDescription> cameras;

  const LocketCameraCapturing({
    required this.controller,
    required this.cameras,
    required super.isFront,
    required super.shots,
  });

  factory LocketCameraCapturing.from(LocketCameraReady ready) {
    return LocketCameraCapturing(
      controller: ready.controller,
      cameras: ready.cameras,
      isFront: ready.isFront,
      shots: ready.shots,
    );
  }

  @override
  List<Object?> get props => [controller, cameras, isFront, shots];
}

class LocketCameraError extends LocketCameraState {
  final String message;

  const LocketCameraError(this.message);

  @override
  List<Object?> get props => [message, isFront, shots];
}

