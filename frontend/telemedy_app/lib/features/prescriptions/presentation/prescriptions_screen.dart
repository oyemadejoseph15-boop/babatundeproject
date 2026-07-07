import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';

part 'prescriptions_screen.g.dart';

// ── Domain model ───────────────────────────────────────────────────────────────

class Medication {
  final String name;
  final String dosage;
  final String frequency;
  final String duration;

  const Medication({
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.duration,
  });

  factory Medication.fromJson(Map<String, dynamic> json) => Medication(
    name: json['name'],
    dosage: json['dosage'],
    frequency: json['frequency'],
    duration: json['duration'],
  );
}

class Prescription {
  final int id;
  final int appointmentId;
  final String diagnosis;
  final List<Medication> medications;
  final String? instructions;
  final DateTime? followUpDate;
  final DateTime createdAt;

  const Prescription({
    required this.id,
    required this.appointmentId,
    required this.diagnosis,
    required this.medications,
    this.instructions,
    this.followUpDate,
    required this.createdAt,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) => Prescription(
    id: json['id'],
    appointmentId: json['appointment_id'],
    diagnosis: json['diagnosis'],
    medications: (json['medications'] as List)
        .map((m) => Medication.fromJson(m as Map<String, dynamic>))
        .toList(),
    instructions: json['instructions'],
    followUpDate: json['follow_up_date'] != null
        ? DateTime.parse(json['follow_up_date'])
        : null,
    createdAt: DateTime.parse(json['created_at']),
  );
}

// ── Provider ───────────────────────────────────────────────────────────────────

@riverpod
Future<List<Prescription>> myPrescriptions(MyPrescriptionsRef ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/prescriptions/my');
  return (response.data as List)
      .map((e) => Prescription.fromJson(e as Map<String, dynamic>))
      .toList();
}

// ── Screen ─────────────────────────────────────────────────────────────────────

class PrescriptionsScreen extends ConsumerWidget {
  const PrescriptionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rxAsync = ref.watch(myPrescriptionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Prescriptions')),
      body: rxAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (prescriptions) {
          if (prescriptions.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.medication_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No prescriptions yet',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.refresh(myPrescriptionsProvider.future),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: prescriptions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) =>
                  _PrescriptionCard(prescription: prescriptions[i]),
            ),
          );
        },
      ),
    );
  }
}

class _PrescriptionCard extends StatelessWidget {
  final Prescription prescription;
  const _PrescriptionCard({required this.prescription});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr = DateFormat(
      'MMM d, yyyy',
    ).format(prescription.createdAt.toLocal());

    return Card(
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.medication,
            color: theme.colorScheme.primary,
            size: 24,
          ),
        ),
        title: Text(
          prescription.diagnosis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          dateStr,
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                Text(
                  'Medications',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...prescription.medications.map((med) => _MedRow(med: med)),
                if (prescription.instructions != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Instructions',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    prescription.instructions!,
                    style: const TextStyle(color: Colors.black87),
                  ),
                ],
                if (prescription.followUpDate != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.event, size: 16, color: Colors.orange),
                      const SizedBox(width: 6),
                      Text(
                        'Follow-up: ${DateFormat('MMM d, yyyy').format(prescription.followUpDate!.toLocal())}',
                        style: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MedRow extends StatelessWidget {
  final Medication med;
  const _MedRow({required this.med});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 8, color: Colors.blue),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${med.name} — ${med.dosage}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${med.frequency} • ${med.duration}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
