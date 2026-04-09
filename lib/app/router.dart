import 'package:go_router/go_router.dart';

// On importe les écrans (on va les créer juste après)
import '../screens/auth/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/quiz/quiz_screen.dart';
import '../screens/quiz/results_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/teacher/teacher_screen.dart';
import '../screens/home/domain_detail_screen.dart';
import '../screens/profile/leaderboard_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
    GoRoute(
      path: '/quiz',
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>? ?? {};
        return QuizScreen(
          domaine: data['domaine'] ?? 'mathematiques',
          sousdomaine: data['sous_domaine'],
        );
      },
    ),
    GoRoute(
      path: '/results',
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>;
        return ResultsScreen(
          score: data['score'],
          total: data['total'],
          domaine: data['domaine'] ?? 'mathematiques',
          erreurs: List<Map<String, dynamic>>.from(data['erreurs'] ?? []),
        );
      },
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/teacher',
      builder: (context, state) => const TeacherScreen(),
    ),
    GoRoute(
      path: '/domain',
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>;
        return DomainDetailScreen(
          domaine: data['domaine'],
          label: data['label'],
          color: data['color'],
        );
      },
    ),
    GoRoute(
      path: '/leaderboard',
      builder: (context, state) => const LeaderboardScreen(),
    ),
  ],
);
