import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:trove/data/response/place/place_model.dart';
import 'package:trove/services/account_service.dart';
import 'package:trove/models/user.dart';
import 'package:trove/core/utils/error_message_helper.dart';
import 'package:trove/presentation/bloc/auth/auth_bloc.dart';
import 'package:trove/presentation/bloc/auth/auth_event.dart';

part 'account_event.dart';
part 'account_state.dart';

class AccountBloc extends Bloc<AccountEvent, AccountState> {
  final AccountService _accountService;

  AccountBloc({required AccountService accountService})
      : _accountService = accountService,
        super(AccountInitial()) {
    on<LoadAccountEvent>(_onLoadAccount);
    on<LoadMyPlacesEvent>(_onLoadMyPlaces);
    on<DeleteMyPlaceEvent>(_onDeleteMyPlace);
    on<UpdateUserInfoEvent>(_onUpdateUserInfo);
    on<UpdateAvatarEvent>(_onUpdateAvatar);
  }

  Future<void> _onLoadAccount(
    LoadAccountEvent event,
    Emitter<AccountState> emit,
  ) async {
    try {
      emit(AccountLoading());
      final user = await _accountService.getUserInfo();
      if (user != null) {
        emit(AccountLoaded(user: user));
      } else {
        // Thống nhất: nếu user null thì emit error, không phải Initial
        emit(AccountError(message: 'User data not available'));
      }
    } catch (e) {
      emit(AccountError(
        message: ErrorMessageHelper.getFriendlyMessage(e),
      ));
    }
  }

  // Future<void> _onLogout(
  //   LogoutEvent event,
  //   Emitter<AccountState> emit,
  // ) async {
  //   // Instantly notify AuthBloc that user has logged out
  //   // This triggers immediate UI update without waiting for API response
  //   event.authBloc.add(AuthLogoutRequested());

  //   // Call logout service in background (non-blocking)
  //   // This clears tokens on server side
  //   try {
  //     await _accountService.logout();
  //   } catch (e) {
  //     // Silently fail - user is already logged out on UI
  //     // We don't want to show error since they're already logged out
  //     // Logout API failure is non-critical since local state is already cleared
  //   }
  // }

  Future<void> _onLoadMyPlaces(
    LoadMyPlacesEvent event,
    Emitter<AccountState> emit,
  ) async {
    try {
      final isLoadMore = event.page > 1;

      // Prevent duplicate requests
      if (isLoadMore &&
          state is MyPlacesLoaded &&
          (state as MyPlacesLoaded).isLoadingMore) {
        return;
      }

      List<PlaceModel> currentPlaces = [];
      String currentStatus = event.status ?? '0';

      if (isLoadMore) {
        if (state is MyPlacesLoaded) {
          final currentState = state as MyPlacesLoaded;
          currentPlaces = currentState.places;
          currentStatus = currentState.status;
          // Keep showing list but indicate loading more
          emit(currentState.copyWith(isLoadingMore: true));
        }
      } else {
        // First page load - show full loading
        emit(MyPlacesLoading());
      }

      final res = await _accountService.getMyPlaces(
        page: event.page,
        status: event.status ?? currentStatus,
      );

      if (res.success && res.data != null) {
        final newPlaces = res.data!.places;
        final hasMore = newPlaces.length >= 20; // Default page size

        if (isLoadMore) {
          emit(MyPlacesLoaded(
            places: [...currentPlaces, ...newPlaces],
            hasMore: hasMore,
            page: event.page,
            status: currentStatus,
            isLoadingMore: false,
          ));
        } else {
          emit(MyPlacesLoaded(
            places: newPlaces,
            hasMore: hasMore,
            page: event.page,
            status: event.status ?? '0',
            isLoadingMore: false,
          ));
        }
      } else {
        emit(MyPlacesError(res.message));
      }
    } catch (e) {
      emit(MyPlacesError(ErrorMessageHelper.getFriendlyMessage(e)));
    }
  }

  Future<void> _onDeleteMyPlace(
    DeleteMyPlaceEvent event,
    Emitter<AccountState> emit,
  ) async {
    try {
      await _accountService.deleteMyPlace(event.placeId);
      emit(MyPlaceDeleteSuccess(event.placeId));
    } catch (e) {
      emit(MyPlacesError(ErrorMessageHelper.getFriendlyMessage(e)));
    }
  }

  Future<void> _onUpdateUserInfo(
    UpdateUserInfoEvent event,
    Emitter<AccountState> emit,
  ) async {
    try {
      final currentUser =
          state is AccountLoaded ? (state as AccountLoaded).user : null;
      emit(UserInfoUpdating(user: currentUser));

      // Update profile
      await _accountService.updateProfile({
        'name': event.name,
        if (event.phone != null) 'phone': event.phone,
      });

      // Reload user info từ API /me
      final updatedUser = await _accountService.getUserInfo();

      if (updatedUser != null) {
        emit(AccountUpdateSuccess(user: updatedUser));
        // Emit AccountLoaded để UI có thể hiển thị data mới
        emit(AccountLoaded(user: updatedUser));
      } else {
        emit(AccountError(message: 'Không thể tải lại thông tin user'));
      }
    } catch (e) {
      emit(AccountError(
        message: e is Exception ? e.toString() : 'Failed to update user info',
      ));
    }
  }

  Future<void> _onUpdateAvatar(
    UpdateAvatarEvent event,
    Emitter<AccountState> emit,
  ) async {
    try {
      final currentUser =
          state is AccountLoaded ? (state as AccountLoaded).user : null;
      emit(AvatarUpdating(user: currentUser));

      await _accountService.updateAvatar(event.avatar);

      // Reload user info
      final updatedUser = await _accountService.getUserInfo();

      if (updatedUser != null) {
        emit(AccountUpdateSuccess(user: updatedUser));
        emit(AccountLoaded(user: updatedUser));
      } else {
        emit(AccountError(message: 'Không thể tải lại thông tin user'));
      }
    } catch (e) {
      emit(AccountError(
        message: ErrorMessageHelper.getFriendlyMessage(e),
      ));
    }
  }
}
