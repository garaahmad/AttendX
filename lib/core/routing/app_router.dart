import 'package:attendx/features/home/ui/screens/add_edit_attendee_screen.dart';
import 'package:attendx/features/home/ui/screens/home_screen.dart';
import 'package:flutter/material.dart';

class AppRouter {
  AppRouter._();

  static const String home = '/';
  static const String addAttendee = '/add-attendee';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        );
      case addAttendee:
        return MaterialPageRoute(
          builder: (_) => const AddEditAttendeeScreen(),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
