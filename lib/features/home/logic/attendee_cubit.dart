import 'dart:async';
import 'package:attendx/features/home/data/models/attendee_model.dart';
import 'package:attendx/features/home/data/repositories/attendee_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'attendee_state.dart';

class AttendeeCubit extends Cubit<AttendeeState> {
  AttendeeCubit({required AttendeeRepository repository})
      : _repository = repository,
        super(const AttendeeState());

  final AttendeeRepository _repository;
  StreamSubscription<List<AttendeeModel>>? _subscription;

  void fetchAttendees() {
    emit(state.copyWith(status: AttendeeStatus.loading));
    _subscription?.cancel();
    _subscription = _repository.getAttendees().listen(
      (attendees) {
        emit(
          state.copyWith(
            status: AttendeeStatus.loaded,
            attendees: attendees,
          ),
        );
      },
      onError: (error) {
        emit(
          state.copyWith(
            status: AttendeeStatus.error,
            errorMessage: error.toString(),
          ),
        );
      },
    );
  }

  Future<void> addAttendee(AttendeeModel attendee) async {
    try {
      await _repository.addAttendee(attendee);
    } catch (error) {
      emit(
        state.copyWith(
          status: AttendeeStatus.error,
          errorMessage: 'Failed to add attendee: $error',
        ),
      );
    }
  }

  Future<void> updateAttendee(AttendeeModel attendee) async {
    try {
      await _repository.updateAttendee(attendee);
    } catch (error) {
      emit(
        state.copyWith(
          status: AttendeeStatus.error,
          errorMessage: 'Failed to update attendee: $error',
        ),
      );
    }
  }

  Future<void> deleteAttendee(String id) async {
    try {
      await _repository.deleteAttendee(id);
    } catch (error) {
      emit(
        state.copyWith(
          status: AttendeeStatus.error,
          errorMessage: 'Failed to delete attendee: $error',
        ),
      );
    }
  }

  Future<void> checkIn(String id) async {
    try {
      final attendee = state.attendees.firstWhere((a) => a.id == id);
      final updated = attendee.copyWith(
        status: AttendanceStatus.present,
        checkInTime: DateTime.now(),
      );
      await _repository.updateAttendee(updated);
    } catch (error) {
      emit(
        state.copyWith(
          status: AttendeeStatus.error,
          errorMessage: 'Failed to check in: $error',
        ),
      );
    }
  }

  Future<void> checkOut(String id) async {
    try {
      final attendee = state.attendees.firstWhere((a) => a.id == id);
      final updated = attendee.copyWith(
        status: AttendanceStatus.present,
        checkOutTime: DateTime.now(),
      );
      await _repository.updateAttendee(updated);
    } catch (error) {
      emit(
        state.copyWith(
          status: AttendeeStatus.error,
          errorMessage: 'Failed to check out: $error',
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
