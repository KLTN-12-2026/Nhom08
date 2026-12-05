import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:trove/core/services/service_provider.dart';
import 'package:trove/models/ticket_type.dart';
import 'package:trove/core/utils/error_message_helper.dart';

import 'ticket_type_event.dart';
import 'ticket_type_state.dart';

class TicketTypeBloc extends Bloc<TicketTypeEvent, TicketTypeState> {
  final Dio _dio;

  TicketTypeBloc({Dio? dio})
      : _dio = dio ?? serviceProvider.apiClient.dio,
        super(const TicketTypeInitial()) {
    on<TicketTypesRequested>(_onTicketTypesRequested);
  }

  Future<void> _onTicketTypesRequested(
    TicketTypesRequested event,
    Emitter<TicketTypeState> emit,
  ) async {
    emit(const TicketTypeLoading());
    try {
      // ApiClient's baseUrl is e.g. http://10.0.2.2:8000/
      // so we include the /api/ prefix here.
      final response = await _dio.get('api/tickets/types');
      final data = response.data;

      if (data is Map<String, dynamic> && data['data'] is List) {
        final list = (data['data'] as List)
            .map((e) => TicketType.fromJson(e as Map<String, dynamic>))
            .toList();
        emit(TicketTypeLoaded(list));
      } else {
        emit(const TicketTypeError('Dữ liệu không hợp lệ từ server'));
      }
    } catch (e) {
      emit(TicketTypeError(ErrorMessageHelper.getFriendlyMessage(e)));
    }
  }
}
