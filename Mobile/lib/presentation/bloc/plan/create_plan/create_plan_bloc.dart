import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';
import 'package:trove/core/services/service_provider.dart';
import 'package:trove/data/request/plan/create_plan_request.dart';
import 'package:trove/data/response/plan/activity_groups_response.dart';
import 'package:trove/models/plan.dart';
import 'package:trove/presentation/screen/place/widgets/price_widget.dart';

part 'create_plan_event.dart';
part 'create_plan_state.dart';

class CreatePlanBloc extends Bloc<CreatePlanEvent, CreatePlanState> {
  static const double _defaultLatitude = 10.762622;
  static const double _defaultLongitude = 106.660172;

  CreatePlanBloc() : super(CreatePlanInitial()) {
    on<LoadActivityGroups>(_onLoadActivityGroups);
    on<ToggleActivityGroup>(_onToggleActivityGroup);
    on<SelectBudget>(_onSelectBudget);
    on<ToggleDistanceFilter>(_onToggleDistanceFilter);
    on<UpdateDistance>(_onUpdateDistance);
    on<UseCurrentLocation>(_onUseCurrentLocation);
    on<SetDefaultLocation>(_onSetDefaultLocation);
    on<CreatePlan>(_onCreatePlan);
    on<SavePlan>(_onSavePlan);
    on<ClearCreatedPlan>(_onClearCreatedPlan);
  }

  Future<void> _onLoadActivityGroups(
    LoadActivityGroups event,
    Emitter<CreatePlanState> emit,
  ) async {
    final currentState = state is CreatePlanLoaded
        ? state as CreatePlanLoaded
        : const CreatePlanLoaded();

    emit(currentState.copyWith(
      activitiesLoading: true,
      clearActivitiesError: true,
    ));

    try {
      final groups = await serviceProvider.categoryService.getActivityGroups();

      // Auto-select first group with valid ID
      final firstWithId = groups.firstWhere(
        (group) => group.id != null,
        orElse: () => groups.first,
      );

      final selectedIds = <int>{};
      if (firstWithId.id != null) {
        selectedIds.add(firstWithId.id!);
      }

      emit(currentState.copyWith(
        activityGroups: groups,
        selectedActivityGroupIds: selectedIds,
        activitiesLoading: false,
      ));
    } catch (e) {
      emit(currentState.copyWith(
        activitiesLoading: false,
        activitiesError: e.toString(),
      ));
    }
  }

  void _onToggleActivityGroup(
    ToggleActivityGroup event,
    Emitter<CreatePlanState> emit,
  ) {
    if (state is! CreatePlanLoaded) return;
    final currentState = state as CreatePlanLoaded;

    final newSelection = Set<int>.from(currentState.selectedActivityGroupIds);

    if (newSelection.contains(event.groupId)) {
      newSelection.remove(event.groupId);
    } else {
      newSelection.add(event.groupId);
    }

    emit(currentState.copyWith(selectedActivityGroupIds: newSelection));
  }

  void _onSelectBudget(
    SelectBudget event,
    Emitter<CreatePlanState> emit,
  ) {
    if (state is! CreatePlanLoaded) return;
    final currentState = state as CreatePlanLoaded;

    emit(currentState.copyWith(
      selectedBudget: event.priceRange,
      clearBudget: event.priceRange == null,
    ));
  }

  void _onToggleDistanceFilter(
    ToggleDistanceFilter event,
    Emitter<CreatePlanState> emit,
  ) {
    if (state is! CreatePlanLoaded) return;
    final currentState = state as CreatePlanLoaded;

    emit(currentState.copyWith(useDistanceFilter: event.enabled));
  }

  void _onUpdateDistance(
    UpdateDistance event,
    Emitter<CreatePlanState> emit,
  ) {
    if (state is! CreatePlanLoaded) return;
    final currentState = state as CreatePlanLoaded;

    emit(currentState.copyWith(distance: event.distance));
  }

  Future<void> _onUseCurrentLocation(
    UseCurrentLocation event,
    Emitter<CreatePlanState> emit,
  ) async {
    if (state is! CreatePlanLoaded) return;
    final currentState = state as CreatePlanLoaded;

    emit(currentState.copyWith(
      fetchingLocation: true,
      locationStatus: 'Đang lấy vị trí...',
    ));

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        emit(currentState.copyWith(
          fetchingLocation: false,
          locationStatus: 'Dịch vụ vị trí đang tắt',
        ));
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        emit(currentState.copyWith(
          fetchingLocation: false,
          locationStatus: 'Bị từ chối quyền truy cập vị trí',
        ));
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      emit(currentState.copyWith(
        fetchingLocation: false,
        latitude: position.latitude,
        longitude: position.longitude,
        locationStatus:
            'Vị trí hiện tại (${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)})',
      ));
    } catch (e) {
      emit(currentState.copyWith(
        fetchingLocation: false,
        locationStatus: 'Không thể lấy vị trí: $e',
      ));
    }
  }

  void _onSetDefaultLocation(
    SetDefaultLocation event,
    Emitter<CreatePlanState> emit,
  ) {
    if (state is! CreatePlanLoaded) return;
    final currentState = state as CreatePlanLoaded;

    emit(currentState.copyWith(
      latitude: _defaultLatitude,
      longitude: _defaultLongitude,
      locationStatus: 'Sử dụng vị trí mặc định (TP.HCM)',
    ));
  }

  int? _mapBudgetValue(PriceRange? range) {
    switch (range) {
      case PriceRange.low:
        return 200000;
      case PriceRange.medium:
        return 400000;
      case PriceRange.high:
        return 600000;
      case null:
        return null;
    }
  }

  Future<void> _onCreatePlan(
    CreatePlan event,
    Emitter<CreatePlanState> emit,
  ) async {
    if (state is! CreatePlanLoaded) return;
    final currentState = state as CreatePlanLoaded;

    if (currentState.selectedActivityGroupIds.isEmpty) {
      emit(const CreatePlanError('Vui lòng chọn ít nhất một nhóm hoạt động'));
      emit(currentState);
      return;
    }

    // if (currentState.latitude == null || currentState.longitude == null) {
    //   emit(const CreatePlanError('Vui lòng bật hoặc chọn vị trí'));
    //   emit(currentState);
    //   return;
    // }

    emit(currentState.copyWith(creatingPlan: true));

    try {
      final request = CreatePlanRequest(
        budget: _mapBudgetValue(currentState.selectedBudget),
        activityGroups: currentState.selectedActivityGroupIds.toList(),
        filters: PlanFilters(
          style: null,
          distanceKm:
              currentState.useDistanceFilter ? currentState.distance : null,
          latitude: currentState.latitude,
          longitude: currentState.longitude,
        ),
        savePlan: false,
      );

      final response = await serviceProvider.planService.createPlan(request);

      if (response.data == null) {
        throw Exception('Không nhận được dữ liệu kế hoạch');
      }

      final plan = Plan.fromJson(response.data!);

      if (plan.places.isEmpty) {
        emit(const CreatePlanError(
            "Hiện mình chưa có đủ địa điểm để tạo kế hoạch theo yêu cầu của bạn. Bạn có thể thêm địa điểm hoặc thử tạo lại nhé "));
        emit(currentState.copyWith(creatingPlan: false));
        return;
      }

      emit(currentState.copyWith(
        creatingPlan: false,
        createdPlan: plan,
      ));
      // Don't emit PlanCreated - let BlocBuilder handle the createdPlan change
    } catch (e) {
      emit(CreatePlanError('Không thể tạo kế hoạch: $e'));
      emit(currentState.copyWith(creatingPlan: false));
    }
  }

  Future<void> _onSavePlan(
    SavePlan event,
    Emitter<CreatePlanState> emit,
  ) async {
    if (state is! CreatePlanLoaded) return;
    final currentState = state as CreatePlanLoaded;

    try {
      if (event.planId != null) {
        // If we have an ID, save by ID
        await serviceProvider.planService.savePlan(event.planId!);
      } else if (currentState.createdPlan != null &&
          currentState.createdPlan!.id != null) {
        await serviceProvider.planService
            .savePlan(currentState.createdPlan!.id!);
      } else {
        // Recreate with save=true
        final request = CreatePlanRequest(
          budget: _mapBudgetValue(currentState.selectedBudget),
          activityGroups: currentState.selectedActivityGroupIds.toList(),
          filters: PlanFilters(
            style: null,
            distanceKm:
                currentState.useDistanceFilter ? currentState.distance : null,
            latitude: currentState.latitude,
            longitude: currentState.longitude,
          ),
          savePlan: true,
        );
        await serviceProvider.planService.createPlan(request);
      }

      emit(const PlanSaved('Đã lưu kế hoạch thành công'));
      emit(currentState);
    } catch (e) {
      emit(CreatePlanError('Lỗi khi lưu kế hoạch: $e'));
      emit(currentState);
    }
  }

  void _onClearCreatedPlan(
    ClearCreatedPlan event,
    Emitter<CreatePlanState> emit,
  ) {
    if (state is! CreatePlanLoaded) return;
    final currentState = state as CreatePlanLoaded;

    emit(currentState.copyWith(clearCreatedPlan: true));
  }
}
