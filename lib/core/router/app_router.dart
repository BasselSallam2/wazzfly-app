import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/screens/login/login_screen.dart';
import '../../features/auth/presentation/screens/onboarding/onboarding_screen.dart';
import '../../features/auth/presentation/screens/register_client/register_client_screen.dart';
import '../../features/auth/presentation/screens/register_freelancer/register_freelancer_screen.dart';
import '../../features/auth/presentation/screens/register_role/register_role_screen.dart';
import '../../features/auth/presentation/screens/reset_password/reset_password_screen.dart';
import '../../features/auth/presentation/screens/splash/splash_screen.dart';
import '../../features/auth/presentation/screens/verify_signup_otp/verify_signup_otp_screen.dart';
import '../../features/chat/presentation/controllers/chats_providers.dart';
import '../../features/chat/presentation/screens/chat_room/chat_room_screen.dart';
import '../../features/chat/presentation/screens/chats_list/chats_list_screen.dart';
import '../../features/notifications/presentation/screens/notifications/notifications_screen.dart';
import '../../features/profile/presentation/screens/find_freelancers/find_freelancers_screen.dart';
import '../../features/profile/presentation/screens/edit_profile/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/profile/profile_screen.dart';
import '../../features/profile/presentation/screens/public_profile/public_profile_screen.dart';
import '../../features/projects/presentation/screens/assign_freelancer/assign_freelancer_screen.dart';
import '../../features/projects/presentation/screens/create_project/create_project_screen.dart';
import '../../features/projects/presentation/screens/milestone_deliver/milestone_deliver_screen.dart';
import '../../features/projects/presentation/screens/my_projects/my_projects_screen.dart';
import '../../features/projects/presentation/screens/project_details/project_details_screen.dart';
import '../../features/reviews/presentation/screens/write_review/write_review_screen.dart';
import '../../features/settings/presentation/screens/change_password/change_password_screen.dart';
import '../../features/settings/presentation/screens/settings/settings_screen.dart';
import '../../features/shells/admin_blocked/admin_blocked_screen.dart';
import '../../features/shells/client_shell/client_shell.dart';
import '../../features/shells/freelancer_shell/freelancer_shell.dart';
import '../../features/shells/placeholder_tab/placeholder_tab.dart';
import '../../features/tickets/presentation/screens/ticket_create/ticket_create_screen.dart';
import '../../features/tickets/presentation/screens/ticket_details/ticket_details_screen.dart';
import '../../features/tickets/presentation/screens/tickets_list/tickets_list_screen.dart';
import '../../features/wallet/presentation/screens/banks/banks_screen.dart';
import '../../features/wallet/presentation/screens/charge_wallet/charge_wallet_screen.dart';
import '../../features/wallet/presentation/screens/transaction_details/transaction_details_screen.dart';
import '../../features/wallet/presentation/screens/wallet/wallet_screen.dart';
import '../../features/wallet/presentation/screens/withdraw/withdraw_screen.dart';
import '../storage/prefs.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = _AuthRouterNotifier(ref);
  ref.onDispose(notifier.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: notifier,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final prefs = ref.read(prefsProvider);
      final loc = state.matchedLocation;

      // While auth is loading or failed (e.g. bad login), allow public routes only
      if (!auth.hasValue) {
        final isPublic = loc == '/splash' ||
            loc == '/onboarding' ||
            loc == '/login' ||
            loc == '/register' ||
            loc.startsWith('/register/') ||
            loc == '/reset-password';
        if (isPublic) {
          return null;
        }
        return '/splash';
      }
      if (!auth.requireValue.bootstrapped) {
        return loc == '/splash' ? null : '/splash';
      }

      final user = auth.requireValue.user;
      final isAuthRoute = loc == '/login' ||
          loc == '/register' ||
          loc.startsWith('/register/') ||
          loc == '/onboarding' ||
          loc == '/splash';

      if (user == null) {
        if (!prefs.onboarded && loc != '/onboarding') return '/onboarding';
        if (prefs.onboarded && (loc == '/splash' || loc == '/onboarding')) {
          return '/login';
        }
        if (!isAuthRoute) return '/login';
        return null;
      }

      String home;
      switch (user.type) {
        case 'client':
          home = '/client/home';
          break;
        case 'freelancer':
          home = '/freelancer/home';
          break;
        case 'admin':
        default:
          home = '/admin-blocked';
      }

      if (isAuthRoute) return home;

      if (user.type == 'client' && loc.startsWith('/freelancer')) return home;
      if (user.type == 'freelancer' && loc.startsWith('/client')) return home;
      if (user.type == 'admin' && loc != '/admin-blocked') return home;

      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterRoleScreen()),
      GoRoute(
        path: '/register/client',
        builder: (_, __) => const RegisterClientScreen(),
      ),
      GoRoute(
        path: '/register/freelancer',
        builder: (_, __) => const RegisterFreelancerScreen(),
      ),
      GoRoute(
        path: '/register/verify-otp',
        builder: (context, state) {
          final extra = state.extra;
          if (extra is! VerifySignupOtpArgs) {
            return const LoginScreen();
          }
          return VerifySignupOtpScreen(args: extra);
        },
      ),
      GoRoute(
        path: '/reset-password',
        builder: (_, __) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/admin-blocked',
        builder: (_, __) => const AdminBlockedScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (_, st) => EditProfileScreen(
          tab: st.uri.queryParameters['tab'],
        ),
      ),
      GoRoute(
        path: '/profile/:id',
        builder: (_, st) =>
            PublicProfileScreen(userId: st.pathParameters['id']!),
      ),
      GoRoute(
        path: '/wallet/tx/:id',
        builder: (_, st) =>
            TransactionDetailsScreen(id: st.pathParameters['id']!),
      ),
      GoRoute(
        path: '/chats/:id',
        builder: (_, st) =>
            ChatRoomScreen(chatId: st.pathParameters['id']!),
      ),
      GoRoute(
        path: '/chats',
        redirect: (ctx, st) async {
          final withId = st.uri.queryParameters['with'];
          if (withId == null || withId.isEmpty) return null;
          try {
            final container = ProviderScope.containerOf(ctx, listen: false);
            final chat = await container
                .read(openChatProvider.notifier)
                .openWith(withId);
            return '/chats/${chat.id}';
          } catch (_) {
            return null;
          }
        },
        builder: (_, __) => const ChatsListScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, __) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/tickets',
        builder: (_, __) => const TicketsListScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (_, st) => TicketCreateScreen(
              initialProjectId: st.uri.queryParameters['project'],
            ),
          ),
          GoRoute(
            path: ':id',
            builder: (_, st) =>
                TicketDetailsScreen(id: st.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/reviews/write/:id',
        builder: (_, st) =>
            WriteReviewScreen(userId: st.pathParameters['id']!),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, __) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'change-password',
            builder: (_, __) => const ChangePasswordScreen(),
          ),
        ],
      ),
      ShellRoute(
        builder: (ctx, st, child) => ClientShell(child: child),
        routes: [
          GoRoute(
            path: '/client/home',
            builder: (_, __) => const HomeTab(role: 'client'),
          ),
          GoRoute(
            path: '/client/projects',
            builder: (_, __) => const MyProjectsScreen(role: 'client'),
            routes: [
              GoRoute(
                path: 'new',
                parentNavigatorKey: null,
                builder: (_, __) => const CreateProjectScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (_, st) =>
                    ProjectDetailsScreen(id: st.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'assign',
                    builder: (_, st) => AssignFreelancerScreen(
                      projectId: st.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/client/freelancers',
            builder: (_, __) => const FindFreelancersScreen(),
          ),
          GoRoute(
            path: '/client/wallet',
            builder: (_, __) => const WalletScreen(role: 'client'),
            routes: [
              GoRoute(
                path: 'charge',
                builder: (_, state) {
                  final e = state.extra;
                  return ChargeWalletScreen(
                    initialAmount: e is num ? e : null,
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: '/client/chats',
            builder: (_, __) => const ChatsListScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, st) =>
                    ChatRoomScreen(chatId: st.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: '/client/profile',
            builder: (_, __) => const ProfileScreen(),
          ),
        ],
      ),
      ShellRoute(
        builder: (ctx, st, child) => FreelancerShell(child: child),
        routes: [
          GoRoute(
            path: '/freelancer/home',
            builder: (_, __) => const HomeTab(role: 'freelancer'),
          ),
          GoRoute(
            path: '/freelancer/projects',
            builder: (_, __) => const MyProjectsScreen(role: 'freelancer'),
            routes: [
              GoRoute(
                path: 'browse',
                builder: (_, __) => const BrowseProjectsScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (_, st) =>
                    ProjectDetailsScreen(id: st.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'milestone/:milestoneId/deliver',
                    builder: (_, st) => MilestoneDeliverScreen(
                      projectId: st.pathParameters['id']!,
                      milestoneId: st.pathParameters['milestoneId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/freelancer/wallet',
            builder: (_, __) => const WalletScreen(role: 'freelancer'),
            routes: [
              GoRoute(
                path: 'withdraw',
                builder: (_, __) => const WithdrawScreen(),
              ),
              GoRoute(
                path: 'banks',
                builder: (_, __) => const BanksScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (_, __) => const AddBankScreen(),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/freelancer/chats',
            builder: (_, __) => const ChatsListScreen(),
          ),
          GoRoute(
            path: '/freelancer/profile',
            builder: (_, __) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
});

class _AuthRouterNotifier extends ChangeNotifier {
  _AuthRouterNotifier(this.ref) {
    _sub = ref.listen<AsyncValue<AuthState>>(
      authControllerProvider,
      (_, __) => notifyListeners(),
    );
  }

  final Ref ref;
  late final ProviderSubscription<AsyncValue<AuthState>> _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}
