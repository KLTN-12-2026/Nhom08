import 'package:equatable/equatable.dart';

abstract class InAppEvent extends Equatable {
  const InAppEvent();

  @override
  List<Object?> get props => [];
}

class LoadInAppPackagesEvent extends InAppEvent {
  const LoadInAppPackagesEvent();
}

class LoadPremiumStatusEvent extends InAppEvent {
  const LoadPremiumStatusEvent();
}

class PurchasePackageEvent extends InAppEvent {
  final String packageId;

  const PurchasePackageEvent(this.packageId);

  @override
  List<Object?> get props => [packageId];
}

class RestorePurchasesEvent extends InAppEvent {
  const RestorePurchasesEvent();
}
