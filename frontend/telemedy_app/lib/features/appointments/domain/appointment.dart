class Appointment {
  final int id;
  final int patientId;
  final int doctorId;
  final DateTime scheduledAt;
  final int durationMinutes;
  final String status;
  final String? symptoms;
  final String? notes;
  final String? agoraChannel;
  final int isPaid;
  final DateTime createdAt;

  const Appointment({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.scheduledAt,
    required this.durationMinutes,
    required this.status,
    this.symptoms,
    this.notes,
    this.agoraChannel,
    required this.isPaid,
    required this.createdAt,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
    id: json['id'],
    patientId: json['patient_id'],
    doctorId: json['doctor_id'],
    scheduledAt: DateTime.parse(json['scheduled_at']),
    durationMinutes: json['duration_minutes'],
    status: json['status'],
    symptoms: json['symptoms'],
    notes: json['notes'],
    agoraChannel: json['agora_channel'],
    isPaid: json['is_paid'],
    createdAt: DateTime.parse(json['created_at']),
  );

  bool get canJoinVideo => status == 'confirmed' || status == 'in_progress';
}
