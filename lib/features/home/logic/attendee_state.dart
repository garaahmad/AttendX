part of 'attendee_cubit.dart';

enum AttendeeStatus { initial, loading, loaded, error }

class AttendeeState extends Equatable {
  const AttendeeState({
    this.status = AttendeeStatus.initial,
    this.attendees = const [],
    this.errorMessage,
  });

  final AttendeeStatus status;
  final List<AttendeeModel> attendees;
  final String? errorMessage;

  AttendeeState copyWith({
    AttendeeStatus? status,
    List<AttendeeModel>? attendees,
    String? errorMessage,
  }) {
    return AttendeeState(
      status: status ?? this.status,
      attendees: attendees ?? this.attendees,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, attendees, errorMessage];
}
