import 'package:attendx/features/home/data/models/attendee_model.dart';
import 'package:attendx/features/home/data/repositories/attendee_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseAttendeeRepository implements AttendeeRepository {
  FirebaseAttendeeRepository({required this.firestore});

  final FirebaseFirestore firestore;

  static const String _collection = 'attendees';

  CollectionReference<Map<String, dynamic>> get _ref =>
      firestore.collection(_collection);

  @override
  Stream<List<AttendeeModel>> getAttendees() {
    return _ref
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => AttendeeModel.fromFirestore(doc))
          .toList();
    });
  }

  @override
  Future<AttendeeModel> getAttendeeById(String id) async {
    final doc = await _ref.doc(id).get();
    if (!doc.exists) {
      throw Exception('Attendee not found');
    }
    return AttendeeModel.fromFirestore(doc);
  }

  @override
  Future<void> addAttendee(AttendeeModel attendee) async {
    final docRef = _ref.doc();
    final newAttendee = attendee.copyWith(
      id: docRef.id,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await docRef.set(newAttendee.toFirestore());
  }

  @override
  Future<void> updateAttendee(AttendeeModel attendee) async {
    await _ref.doc(attendee.id).update({
      ...attendee.copyWith(updatedAt: DateTime.now()).toFirestore(),
      'createdAt': Timestamp.fromDate(attendee.createdAt),
    });
  }

  @override
  Future<void> deleteAttendee(String id) async {
    await _ref.doc(id).delete();
  }
}
