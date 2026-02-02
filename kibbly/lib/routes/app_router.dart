import 'package:go_router/go_router.dart';
import '../screens/screens.dart';

/// App route paths
class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String ageGate = '/age-gate';
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String createFamily = '/create-family';
  static const String joinFamily = '/join-family';
  static const String inviteMembers = '/invite-members';
  static const String home = '/home';
  static const String taskBoard = '/tasks';
  static const String taskDetail = '/tasks/:taskId';
  static const String createTask = '/tasks/create';
  static const String editTask = '/tasks/:taskId/edit';
  static const String leaderboard = '/leaderboard';
  static const String profile = '/profile';
  static const String rewardStore = '/rewards';
  static const String familySettings = '/family-settings';
  static const String notifications = '/notifications';
  static const String weeklyReport = '/weekly-report';
  static const String shoppingList = '/shopping';
  static const String privacyPolicy = '/privacy-policy';
  static const String termsOfService = '/terms-of-service';
  static const String accountSettings = '/account-settings';
  static const String offDays = '/off-days';
  static const String offDaysForMember = '/off-days/:memberId';
}

/// Shell route for bottom navigation
class AppRouter {
  static GoRouter router({
    required bool isLoggedIn,
    required bool hasFamily,
    bool isAgeVerified = false,
  }) {
    return GoRouter(
      initialLocation: AppRoutes.splash,
      redirect: (context, state) {
        final path = state.matchedLocation;

        // Routes that never require age verification or auth
        const publicRoutes = [
          AppRoutes.splash,
          AppRoutes.onboarding,
          AppRoutes.signIn,
          AppRoutes.signUp,
          AppRoutes.ageGate,
          AppRoutes.privacyPolicy,
          AppRoutes.termsOfService,
        ];

        // After auth, if age not verified, redirect to age gate
        // (but allow public routes freely)
        if (isLoggedIn && !isAgeVerified && !publicRoutes.contains(path)) {
          return AppRoutes.ageGate;
        }

        return null; // No redirect needed
      },
      routes: [
        // ─── Auth Routes ──────────────────────────────────
        GoRoute(
          path: AppRoutes.splash,
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: AppRoutes.ageGate,
          builder: (context, state) => const AgeGateScreen(),
        ),
        GoRoute(
          path: AppRoutes.signIn,
          builder: (context, state) => const SignInScreen(),
        ),
        GoRoute(
          path: AppRoutes.signUp,
          builder: (context, state) => const SignUpScreen(),
        ),

        // ─── Family Setup ─────────────────────────────────
        GoRoute(
          path: AppRoutes.createFamily,
          builder: (context, state) => const CreateFamilyScreen(),
        ),
        GoRoute(
          path: AppRoutes.joinFamily,
          builder: (context, state) => const JoinFamilyScreen(),
        ),
        GoRoute(
          path: AppRoutes.inviteMembers,
          builder: (context, state) => const InviteMembersScreen(),
        ),

        // ─── Main App (with bottom nav) ───────────────────
        ShellRoute(
          builder: (context, state, child) {
            return MainShell(child: child);
          },
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => const HomeScreen(),
            ),
            GoRoute(
              path: AppRoutes.taskBoard,
              builder: (context, state) => const TaskBoardScreen(),
            ),
            GoRoute(
              path: AppRoutes.shoppingList,
              builder: (context, state) => const ShoppingListScreen(),
            ),
            GoRoute(
              path: AppRoutes.leaderboard,
              builder: (context, state) => const LeaderboardScreen(),
            ),
            GoRoute(
              path: AppRoutes.rewardStore,
              builder: (context, state) => const RewardStoreScreen(),
            ),
            GoRoute(
              path: AppRoutes.profile,
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),

        // ─── Detail / Modal Routes ────────────────────────
        GoRoute(
          path: AppRoutes.taskDetail,
          builder: (context, state) {
            final taskId = state.pathParameters['taskId']!;
            return TaskDetailScreen(taskId: taskId);
          },
        ),
        GoRoute(
          path: AppRoutes.createTask,
          builder: (context, state) => const CreateEditTaskScreen(),
        ),
        GoRoute(
          path: AppRoutes.editTask,
          builder: (context, state) {
            final taskId = state.pathParameters['taskId']!;
            return CreateEditTaskScreen(taskId: taskId);
          },
        ),
        GoRoute(
          path: AppRoutes.familySettings,
          builder: (context, state) => const FamilySettingsScreen(),
        ),
        GoRoute(
          path: AppRoutes.notifications,
          builder: (context, state) => const NotificationsScreen(),
        ),
        GoRoute(
          path: AppRoutes.weeklyReport,
          builder: (context, state) => const WeeklyReportScreen(),
        ),
        GoRoute(
          path: AppRoutes.privacyPolicy,
          builder: (context, state) => const PrivacyPolicyScreen(),
        ),
        GoRoute(
          path: AppRoutes.termsOfService,
          builder: (context, state) => const TermsOfServiceScreen(),
        ),
        GoRoute(
          path: AppRoutes.accountSettings,
          builder: (context, state) => const AccountSettingsScreen(),
        ),
        GoRoute(
          path: AppRoutes.offDays,
          builder: (context, state) {
            final memberId = state.uri.queryParameters['memberId'];
            return OffDaysScreen(memberId: memberId);
          },
        ),
        GoRoute(
          path: AppRoutes.offDaysForMember,
          builder: (context, state) {
            final memberId = state.pathParameters['memberId']!;
            return OffDaysScreen(memberId: memberId);
          },
        ),
      ],
    );
  }
}
