part of 'camera_bloc.dart';

sealed class LocketCameraEvent extends Equatable {
  const LocketCameraEvent();

  @override
  List<Object?> get props => [];
}

class LocketCameraInitialized extends LocketCameraEvent {
  const LocketCameraInitialized();
}

class LocketCameraSwitched extends LocketCameraEvent {
  const LocketCameraSwitched();
}

class LocketCameraCaptured extends LocketCameraEvent {
  const LocketCameraCaptured();
}

class LocketCameraShotRemoved extends LocketCameraEvent {
  final int index;
  const LocketCameraShotRemoved(this.index);

  @override
  List<Object?> get props => [index];
}

class LocketCameraCanceled extends LocketCameraEvent {
  const LocketCameraCanceled();
}

class LocketCameraDisposed extends LocketCameraEvent {
  const LocketCameraDisposed();
}

