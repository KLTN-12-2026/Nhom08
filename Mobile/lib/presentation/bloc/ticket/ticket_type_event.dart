import 'package:equatable/equatable.dart';

abstract class TicketTypeEvent extends Equatable {
  const TicketTypeEvent();

  @override
  List<Object?> get props => [];
}

class TicketTypesRequested extends TicketTypeEvent {
  const TicketTypesRequested();
}
