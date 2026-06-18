import 'package:attendx/core/helpers/validators.dart';
import 'package:attendx/features/home/data/models/attendee_model.dart';
import 'package:attendx/features/home/logic/attendee_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddEditAttendeeScreen extends StatefulWidget {
  const AddEditAttendeeScreen({super.key, this.attendee});

  final AttendeeModel? attendee;

  bool get isEditing => attendee != null;

  @override
  State<AddEditAttendeeScreen> createState() => _AddEditAttendeeScreenState();
}

class _AddEditAttendeeScreenState extends State<AddEditAttendeeScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _departmentController;
  AttendanceStatus _selectedStatus = AttendanceStatus.absent;

  @override
  void initState() {
    super.initState();
    _firstNameController =
        TextEditingController(text: widget.attendee?.firstName ?? '');
    _lastNameController =
        TextEditingController(text: widget.attendee?.lastName ?? '');
    _emailController =
        TextEditingController(text: widget.attendee?.email ?? '');
    _phoneController =
        TextEditingController(text: widget.attendee?.phone ?? '');
    _departmentController =
        TextEditingController(text: widget.attendee?.department ?? '');
    _selectedStatus = widget.attendee?.status ?? AttendanceStatus.absent;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final cubit = context.read<AttendeeCubit>();
    final now = DateTime.now();

    if (widget.isEditing) {
      final updated = widget.attendee!.copyWith(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        department: _departmentController.text.trim(),
        status: _selectedStatus,
        updatedAt: now,
      );
      cubit.updateAttendee(updated);
    } else {
      final newAttendee = AttendeeModel(
        id: '', // Will be set by repository
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        department: _departmentController.text.trim(),
        status: _selectedStatus,
        createdAt: now,
        updatedAt: now,
      );
      cubit.addAttendee(newAttendee);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'Attendee updated successfully'
                : 'Attendee added successfully',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.isEditing;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Attendee' : 'Add Attendee'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Personal Information Section
              Text(
                'Personal Information',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _firstNameController,
                      decoration: const InputDecoration(
                        labelText: 'First Name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          Validators.validateName(value, fieldName: 'First name'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _lastNameController,
                      decoration: const InputDecoration(
                        labelText: 'Last Name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          Validators.validateName(value, fieldName: 'Last name'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: Validators.validateEmail,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                validator: Validators.validatePhone,
              ),
              const SizedBox(height: 24),

              // Work Information Section
              Text(
                'Work Information',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _departmentController,
                decoration: const InputDecoration(
                  labelText: 'Department',
                  prefixIcon: Icon(Icons.business_outlined),
                ),
                textInputAction: TextInputAction.done,
                validator: Validators.validateDepartment,
              ),
              const SizedBox(height: 16),

              // Status Section
              Text(
                'Attendance Status',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<AttendanceStatus>(
                initialValue: _selectedStatus,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.assignment_turned_in_outlined),
                ),
                items: AttendanceStatus.values.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.label),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedStatus = value);
                  }
                },
              ),
              const SizedBox(height: 32),

              // Submit Button
              FilledButton(
                onPressed: _submit,
                child: Text(isEditing ? 'Update Attendee' : 'Add Attendee'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
