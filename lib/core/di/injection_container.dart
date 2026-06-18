import 'package:attendx/features/home/data/repositories/attendee_repository.dart';
import 'package:attendx/features/home/data/repositories/firebase_attendee_repository.dart';
import 'package:attendx/features/home/logic/attendee_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Firestore
  final firestore = FirebaseFirestore.instance;
  getIt.registerLazySingleton<FirebaseFirestore>(() => firestore);

  // Repositories
  getIt.registerLazySingleton<AttendeeRepository>(
    () => FirebaseAttendeeRepository(firestore: getIt()),
  );

  // Cubits
  getIt.registerFactory<AttendeeCubit>(
    () => AttendeeCubit(repository: getIt()),
  );
}
