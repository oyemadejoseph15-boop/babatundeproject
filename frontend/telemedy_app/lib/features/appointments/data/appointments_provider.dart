import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../domain/appointment.dart';

part 'appointments_provider.g.dart';

@riverpod
Future<List<Appointment>> myAppointments(MyAppointmentsRef ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/appointments/my');
  return (response.data as List)
      .map((e) => Appointment.fromJson(e as Map<String, dynamic>))
      .toList();
}

@riverpod
class BookAppointment extends _$BookAppointment {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  Future<int> book({
    required int doctorId,
    required DateTime scheduledAt,
    required int durationMinutes,
    String? symptoms,
  }) async {
    state = const AsyncValue.loading();
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post(
        '/appointments/',
        data: {
          'doctor_id': doctorId,
          'scheduled_at': scheduledAt.toUtc().toIso8601String(),
          'duration_minutes': durationMinutes,
          if (symptoms != null) 'symptoms': symptoms,
        },
      );
      state = const AsyncValue.data(null);
      ref.invalidate(myAppointmentsProvider);
      return response.data['id'] as int;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}
