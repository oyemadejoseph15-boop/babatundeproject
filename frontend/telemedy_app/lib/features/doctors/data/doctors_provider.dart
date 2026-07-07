import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_client.dart';
import '../domain/doctor.dart';

part 'doctors_provider.g.dart';

@riverpod
Future<List<Doctor>> doctors(DoctorsRef ref, {String? specialization}) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get(
    '/doctors',
    queryParameters: {
      if (specialization != null && specialization.isNotEmpty)
        'specialization': specialization,
    },
  );
  return (response.data as List)
      .map((e) => Doctor.fromJson(e as Map<String, dynamic>))
      .toList();
}

@riverpod
Future<Doctor> doctor(DoctorRef ref, int doctorId) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/doctors/$doctorId');
  return Doctor.fromJson(response.data as Map<String, dynamic>);
}
