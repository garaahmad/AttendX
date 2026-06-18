import 'package:attendx/features/home/data/models/attendee_model.dart';

abstract class AttendeeRepository {
  Stream<List<AttendeeModel>> getAttendees();

  Future<AttendeeModel> getAttendeeById(String id);

  Future<void> addAttendee(AttendeeModel attendee);

  Future<void> updateAttendee(AttendeeModel attendee);

  Future<void> deleteAttendee(String id);
}
