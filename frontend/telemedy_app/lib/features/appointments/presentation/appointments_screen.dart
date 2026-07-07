import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../data/appointments_provider.dart';
import '../domain/appointment.dart';

class AppointmentsScreen extends ConsumerWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apptAsync = ref.watch(myAppointmentsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Appointments')),
      body: apptAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (appointments) {
          if (appointments.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No appointments yet',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          // Sort: upcoming first
          final sorted = [...appointments]
            ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

          return RefreshIndicator(
            onRefresh: () => ref.refresh(myAppointmentsProvider.future),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: sorted.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _AppointmentCard(appointment: sorted[i]),
            ),
          );
        },
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  const _AppointmentCard({required this.appointment});

  Color _statusColor(String status) => switch (status) {
    'confirmed' => Colors.green,
    'pending' => Colors.orange,
    'in_progress' => Colors.blue,
    'completed' => Colors.grey,
    'cancelled' => Colors.red,
    _ => Colors.grey,
  };

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(appointment.status);
    final theme = Theme.of(context);
    final dateStr = DateFormat(
      'EEE, MMM d • h:mm a',
    ).format(appointment.scheduledAt.toLocal());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    dateStr,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    appointment.status.replaceAll('_', ' ').toUpperCase(),
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.timer_outlined, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '${appointment.durationMinutes} min',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                if (appointment.isPaid == 1) ...[
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.check_circle_outline,
                    size: 14,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Paid',
                    style: TextStyle(color: Colors.green, fontSize: 13),
                  ),
                ],
              ],
            ),
            if (appointment.symptoms != null) ...[
              const SizedBox(height: 8),
              Text(
                'Symptoms: ${appointment.symptoms}',
                style: const TextStyle(fontSize: 13, color: Colors.black54),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            // Join video button
            if (appointment.canJoinVideo) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => context.go('/video/${appointment.id}'),
                  icon: const Icon(Icons.videocam, size: 18),
                  label: const Text('Join Consultation'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
