import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/doctors/presentation/doctors_list_screen.dart';
import '../../features/doctors/presentation/doctor_detail_screen.dart';
import '../../features/appointments/presentation/book_appointment_screen.dart';
import '../../features/appointments/presentation/appointments_screen.dart';
import '../../features/video/presentation/video_call_screen.dart';
import '../../features/prescriptions/presentation/prescriptions_screen.dart';
import '../auth/auth_provider.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(AppRouterRef ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isOnAuth = state.matchedLocation.startsWith('/login') ||
          state.matchedLocation.startsWith('/register');

      if (!isLoggedIn && !isOnAuth) return '/login';
      if (isLoggedIn && isOnAuth) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/doctors', builder: (_, __) => const DoctorsListScreen()),
      GoRoute(
        path: '/doctors/:id',
        builder: (_, state) =>
            DoctorDetailScreen(doctorId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/book/:doctorId',
        builder: (_, state) =>
            BookAppointmentScreen(doctorId: int.parse(state.pathParameters['doctorId']!)),
      ),
      GoRoute(path: '/appointments', builder: (_, __) => const AppointmentsScreen()),
      GoRoute(
        path: '/video/:appointmentId',
        builder: (_, state) => VideoCallScreen(
          appointmentId: int.parse(state.pathParameters['appointmentId']!),
        ),
      ),
      GoRoute(path: '/prescriptions', builder: (_, __) => const PrescriptionsScreen()),
    ],
  );
}
