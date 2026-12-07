import 'package:equatable/equatable.dart';
import '../../../data/response/premium/premium_status_response.dart';

abstract class InAppState extends Equatable {
  const InAppState();

  @override
  List<Object?> get props => [];
}

class InAppInitial extends InAppState {
  const InAppInitial();
}

class InAppLoading extends InAppState {
  const InAppLoading();
}

class InAppLoaded extends InAppState {
  final List<ProPackage> packages;

  const InAppLoaded(this.packages);

  @override
  List<Object?> get props => [packages];
}

class PremiumStatusLoading extends InAppState {
  const PremiumStatusLoading();
}

class PremiumStatusLoaded extends InAppState {
  final PremiumStatusData premiumStatus;

  const PremiumStatusLoaded(this.premiumStatus);

  @override
  List<Object?> get props => [premiumStatus];
}

class InAppPurchasing extends InAppState {
  const InAppPurchasing();
}

class InAppPurchaseSuccess extends InAppState {
  const InAppPurchaseSuccess();
}

class InAppPurchaseError extends InAppState {
  final String message;

  const InAppPurchaseError(this.message);

  @override
  List<Object?> get props => [message];
}

class InAppError extends InAppState {
  final String message;

  const InAppError(this.message);

  @override
  List<Object?> get props => [message];
}

// Comprehensive state holding both premium status and packages
// This prevents state conflicts when loading packages after premium status
class InAppContentLoaded extends InAppState {
  final PremiumStatusData? premiumStatus;
  final List<ProPackage> packages;
  final bool isLoadingPackages;

  const InAppContentLoaded({
    this.premiumStatus,
    this.packages = const [],
    this.isLoadingPackages = false,
  });

  InAppContentLoaded copyWith({
    PremiumStatusData? premiumStatus,
    List<ProPackage>? packages,
    bool? isLoadingPackages,
  }) {
    return InAppContentLoaded(
      premiumStatus: premiumStatus ?? this.premiumStatus,
      packages: packages ?? this.packages,
      isLoadingPackages: isLoadingPackages ?? this.isLoadingPackages,
    );
  }

  @override
  List<Object?> get props => [premiumStatus, packages, isLoadingPackages];
}

// Model for hardcoded package
class ProPackage extends Equatable {
  final String id;
  final String title;
  final String price;
  final String period;
  final bool isPopular;
  final String? description;

  const ProPackage({
    required this.id,
    required this.title,
    required this.price,
    required this.period,
    this.isPopular = false,
    this.description,
  });

  @override
  List<Object?> get props => [id, title, price, period, isPopular, description];
}
