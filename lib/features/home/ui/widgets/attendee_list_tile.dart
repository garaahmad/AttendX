import 'package:attendx/core/widgets/status_badge.dart';
import 'package:attendx/features/home/data/models/attendee_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AttendeeListTile extends StatelessWidget {
  const AttendeeListTile({
    super.key,
    required this.attendee,
    this.onTap,
    this.onDelete,
    this.onCheckIn,
    this.onCheckOut,
  });

  final AttendeeModel attendee;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onCheckIn;
  final VoidCallback? onCheckOut;

  Color _statusColor() {
    switch (attendee.status) {
      case AttendanceStatus.present:
        return Colors.green;
      case AttendanceStatus.absent:
        return Colors.red;
      case AttendanceStatus.late:
        return Colors.orange;
      case AttendanceStatus.excused:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeFormat = DateFormat('hh:mm a');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor:
                    theme.colorScheme.primaryContainer.withValues(alpha: 0.7),
                child: Text(
                  attendee.fullName.isNotEmpty
                      ? attendee.fullName[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attendee.fullName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      attendee.department,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (attendee.checkInTime != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'In: ${timeFormat.format(attendee.checkInTime!)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (attendee.checkOutTime != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Out: ${timeFormat.format(attendee.checkOutTime!)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StatusBadge(
                    label: attendee.status.label,
                    color: _statusColor(),
                  ),
                  const SizedBox(height: 4),
                  if (attendee.status != AttendanceStatus.present &&
                      onCheckIn != null)
                    IconButton(
                      onPressed: onCheckIn,
                      icon: const Icon(Icons.login_rounded, size: 20),
                      tooltip: 'Check In',
                      visualDensity: VisualDensity.compact,
                      style: IconButton.styleFrom(
                        backgroundColor:
                            Colors.green.withValues(alpha: 0.1),
                        foregroundColor: Colors.green,
                      ),
                    ),
                  if (attendee.status == AttendanceStatus.present &&
                      onCheckOut != null &&
                      attendee.checkOutTime == null)
                    IconButton(
                      onPressed: onCheckOut,
                      icon: const Icon(Icons.logout_rounded, size: 20),
                      tooltip: 'Check Out',
                      visualDensity: VisualDensity.compact,
                      style: IconButton.styleFrom(
                        backgroundColor:
                            Colors.orange.withValues(alpha: 0.1),
                        foregroundColor: Colors.orange,
                      ),
                    ),
                ],
              ),
              if (onDelete != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  tooltip: 'Delete',
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.red.withValues(alpha: 0.1),
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
