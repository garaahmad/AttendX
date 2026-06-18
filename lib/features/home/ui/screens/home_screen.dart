import 'package:attendx/core/widgets/app_error_widget.dart';
import 'package:attendx/core/widgets/app_loading_widget.dart';
import 'package:attendx/core/widgets/confirm_dialog.dart';
import 'package:attendx/core/widgets/empty_state_widget.dart';
import 'package:attendx/features/home/data/models/attendee_model.dart';
import 'package:attendx/features/home/logic/attendee_cubit.dart';
import 'package:attendx/features/home/ui/screens/add_edit_attendee_screen.dart';
import 'package:attendx/features/home/ui/widgets/attendee_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AttendeeCubit>().fetchAttendees();
  }

  Future<void> _onRefresh() async {
    context.read<AttendeeCubit>().fetchAttendees();
  }

  Future<void> _deleteAttendee(String id, String name) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete Attendee',
      message: 'Are you sure you want to delete $name?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed && mounted) {
      context.read<AttendeeCubit>().deleteAttendee(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$name has been deleted'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _navigateToAdd() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<AttendeeCubit>(),
          child: const AddEditAttendeeScreen(),
        ),
      ),
    );
  }

  void _navigateToEdit(AttendeeModel attendee) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<AttendeeCubit>(),
          child: AddEditAttendeeScreen(attendee: attendee),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AttendX'),
        actions: [
          IconButton(
            onPressed: _onRefresh,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: BlocConsumer<AttendeeCubit, AttendeeState>(
        listenWhen: (previous, current) =>
            current.status == AttendeeStatus.error &&
            current.errorMessage != null,
        listener: (context, state) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: Theme.of(context).colorScheme.error,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          });
        },
        builder: (context, state) {
          switch (state.status) {
            case AttendeeStatus.initial:
            case AttendeeStatus.loading:
              return const AppLoadingWidget(message: 'Loading attendees...');
            case AttendeeStatus.error:
              return AppErrorWidget(
                message: state.errorMessage ?? 'Unknown error occurred',
                onRetry: _onRefresh,
              );
            case AttendeeStatus.loaded:
              if (state.attendees.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.people_outline_rounded,
                  title: 'No Attendees Yet',
                  subtitle:
                      'Tap the button below to add your first attendee.',
                  actionLabel: 'Add Attendee',
                  onAction: _navigateToAdd,
                );
              }
              return RefreshIndicator(
                onRefresh: () async => _onRefresh(),
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 80),
                  itemCount: state.attendees.length,
                  itemBuilder: (context, index) {
                    final attendee = state.attendees[index];
                    return AttendeeListTile(
                      attendee: attendee,
                      onTap: () => _navigateToEdit(attendee),
                      onDelete: () =>
                          _deleteAttendee(attendee.id, attendee.fullName),
                      onCheckIn: () => context
                          .read<AttendeeCubit>()
                          .checkIn(attendee.id),
                      onCheckOut: () => context
                          .read<AttendeeCubit>()
                          .checkOut(attendee.id),
                    );
                  },
                ),
              );
          }
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAdd,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add'),
      ),
    );
  }
}
