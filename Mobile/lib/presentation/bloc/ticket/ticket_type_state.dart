import 'package:equatable/equatable.dart';
import 'package:trove/models/ticket_type.dart';

abstract class TicketTypeState extends Equatable {
  const TicketTypeState();

  @override
  List<Object?> get props => [];
}

class TicketTypeInitial extends TicketTypeState {
  const TicketTypeInitial();
}

class TicketTypeLoading extends TicketTypeState {
  const TicketTypeLoading();
}

class TicketTypeLoaded extends TicketTypeState {
  final List<TicketType> types;

  const TicketTypeLoaded(this.types);

  @override
  List<Object?> get props => [types];
}

class TicketTypeError extends TicketTypeState {
  final String message;

  const TicketTypeError(this.message);

  @override
  List<Object?> get props => [message];
}
