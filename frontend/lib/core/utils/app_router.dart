import "package:flutter/material.dart";
import "package:go_router/go_router.dart";
import "../../features/add_dish/add_dish_screen.dart";
import "../../features/auth/forgot_password_screen.dart";
import "../../features/auth/login_screen.dart";
import "../../features/auth/signup_screen.dart";
import "../../features/auth/verify_otp_screen.dart";
import "../../features/dish_detail/dish_detail_screen.dart";
import "../../features/favorites/favorites_screen.dart";
import "../../features/home/app_shell.dart";
import "../../features/home/home_screen.dart";
import "../../features/region/region_screen.dart";
import "../../features/settings/settings_screen.dart";

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: "/",
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/",
                builder: (context, state) =>
                    HomeScreen(onDishTap: (id) => context.push("/dish/$id")),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/regions",
                builder: (context, state) =>
                    RegionScreen(onDishTap: (id) => context.push("/dish/$id")),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/add",
                builder: (context, state) => const AddDishScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/favorites",
                builder: (context, state) => const FavoritesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: "/settings",
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: "/dish/:id",
        builder: (context, state) {
          final id = state.pathParameters["id"]!;
          return DishDetailScreen(dishId: id);
        },
      ),
      GoRoute(
        path: "/login",
        builder: (context, state) => LoginScreen(
          onSignupTap: () => context.push("/signup"),
          onForgotTap: () => context.push("/forgot"),
        ),
      ),
      GoRoute(
        path: "/signup",
        builder: (context, state) =>
            SignupScreen(onLoginTap: () => context.pop()),
      ),
      GoRoute(
        path: "/forgot",
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: "/verify",
        builder: (context, state) {
          final email = state.uri.queryParameters["email"] ?? "";
          return VerifyOtpScreen(email: email);
        },
      ),
    ],
  );
}
