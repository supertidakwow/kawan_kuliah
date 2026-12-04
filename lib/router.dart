import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import 'screens/auth/auth_screens.dart';
import 'screens/ai/ai_chat_screen.dart';
import 'screens/courses/course_detail_screen.dart';
import 'screens/courses/courses_screen.dart';
import 'screens/courses/document_preview_screen.dart';
import 'screens/courses/summary_screen.dart';
import 'screens/forum/add_thread_screen.dart';
import 'screens/coming_soon_screen.dart';
import 'screens/forum/thread_screen.dart';
import 'screens/home/dashboard_screen.dart';
import 'screens/home/home_shell.dart';
import 'screens/home/notifications_screen.dart';
import 'screens/profile/change_password_screen.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/profile/faq_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/quiz/quiz_model_screen.dart';
import 'screens/quiz/quiz_play_screen.dart';
import 'screens/quiz/quiz_result_screen.dart';
import 'screens/quiz/quiz_setup_screen.dart';
import 'screens/splash_screen.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    GoRoute(path: '/', builder: (_, _) => const SplashScreen()),
    GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
    GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
    GoRoute(
      path: '/verify-email',
      builder: (_, state) => EmailVerifyScreen(email: state.uri.queryParameters['email'] ?? ''),
    ),
    GoRoute(
      path: '/otp',
      builder: (_, state) => OtpScreen(email: state.uri.queryParameters['email'] ?? ''),
    ),
    GoRoute(path: '/register-success', builder: (_, _) => const RegisterSuccessScreen()),
    GoRoute(path: '/forgot-password', builder: (_, _) => const ForgotPasswordScreen()),
    GoRoute(
      path: '/reset-otp',
      builder: (_, state) => ResetOtpScreen(email: state.uri.queryParameters['email'] ?? ''),
    ),
    GoRoute(
      path: '/new-password',
      builder: (_, state) => NewPasswordScreen(fromProfile: state.uri.queryParameters['from'] == 'profile'),
    ),
    GoRoute(
      path: '/password-success',
      builder: (_, state) => PasswordSuccessScreen(fromProfile: state.uri.queryParameters['from'] == 'profile'),
    ),
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => HomeShell(navigationShell: shell),
      branches: <StatefulShellBranch>[
        StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, _) => const DashboardScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/courses', builder: (_, _) => const CoursesScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/forum', builder: (_, _) => const ComingSoonScreen(
          feature: 'Forum',
          description: 'Diskusi bersama teman kuliah akan tersedia di sini.',
          icon: Icons.chat_bubble_outline,
        ))]),
        StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen())]),
      ],
    ),
    GoRoute(path: '/notifications', builder: (_, _) => const NotificationsScreen()),
    GoRoute(path: '/faq', builder: (_, _) => const FaqScreen()),
    GoRoute(path: '/profile/edit', builder: (_, _) => const EditProfileScreen()),
    GoRoute(path: '/profile/password', builder: (_, _) => const ChangePasswordScreen()),
    GoRoute(path: '/forum/new', builder: (_, _) => const AddThreadScreen()),
    GoRoute(
      path: '/forum/:id',
      builder: (_, state) => ThreadScreen(threadId: state.pathParameters['id']!),
    ),
    GoRoute(path: '/courses/:id', builder: (_, state) => CourseDetailScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
      path: '/courses/:id/summary',
      builder: (_, state) => SummaryScreen(courseId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/courses/:id/quiz',
      builder: (_, state) => QuizSetupScreen(courseId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/courses/:id/quiz/models',
      builder: (_, state) => QuizModelScreen(courseId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/courses/:id/quiz/play/:mode',
      builder: (_, state) => QuizPlayScreen(
        courseId: state.pathParameters['id']!,
        mode: state.pathParameters['mode']!,
      ),
    ),
    GoRoute(
      path: '/courses/:id/quiz/result',
      builder: (_, state) => QuizResultScreen(courseId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/courses/:id/chat',
      builder: (_, state) => AiChatScreen(courseId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/courses/:id/document',
      builder: (_, state) => DocumentPreviewScreen(title: state.uri.queryParameters['title'] ?? 'Laravel Installation'),
    ),
  ],
);




