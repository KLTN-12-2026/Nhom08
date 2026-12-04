import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trove/presentation/bloc/account/account_bloc.dart';
import 'package:trove/presentation/bloc/bloc_factory.dart';
import 'package:trove/presentation/screen/account/widgets/require_login_widget.dart';
import 'package:trove/presentation/screen/account/widgets/account_unauthenticated_screen.dart';
import 'package:trove/presentation/widgets/app_version/app_version.dart';
import 'package:trove/presentation/widgets/auth_builder.dart';
import 'package:trove/presentation/widgets/api_mode_badge.dart';
import 'package:trove/presentation/widgets/notification/nav_bar_visibility_notification.dart';
import '../../../core/config/themes/app_colors.dart';
import 'widgets/user_info_card.dart';
import '../../widgets/card/places_limit_card.dart';
import 'widgets/action_list.dart';
import 'widgets/account_skeleton_screen.dart';

/// AccountScreen - Main entry point for the account tab
///
/// This screen uses AuthBuilder to handle authentication state
/// and provides the AccountBloc to its children.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthBuilder(
      authenticated: (context, user) {
        return BlocProvider(
          // Create bloc and dispatch initial event
          create: (context) =>
              blocFactory.createAccountBloc()..add(LoadAccountEvent()),
          child: const _AccountView(),
        );
      },
      unauthenticated: (context) {
        return const AccountUnauthenticatedView();
      },
      loading: (context) {
        return const Scaffold(
          backgroundColor: backgroundSecondary,
          body: SafeArea(
            child: AccountScreenSkeleton(),
          ),
        );
      },
      error: (context, error) {
        return Container(
          color: Colors.red,
          child: AccountUnauthenticatedView(),
        );
      },
    );
  }
}

/// _AccountView - Pure presentation widget
///
/// Separated from AccountScreen to keep concerns clear:
/// - AccountScreen: routing and Bloc lifecycle
/// - _AccountView: UI rendering and state handling
class _AccountView extends StatefulWidget {
  const _AccountView();

  @override
  State<_AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<_AccountView> {
  @override
  void initState() {
    super.initState();

    // Ensure nav bar is visible when entering this screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NavBarVisibilityNotification(true).dispatch(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundSecondary,
      body: SafeArea(
        child: BlocBuilder<AccountBloc, AccountState>(
          builder: (context, state) => _buildContent(context, state),
        ),
      ),
    );
  }

  /// Build UI based on current state
  Widget _buildContent(BuildContext context, AccountState state) {
    return switch (state) {
      AccountLoading() => const AccountScreenSkeleton(),
      AccountError() => _buildErrorView(context, state),
      AccountLoaded() => _buildLoadedView(state),
      _ => const AccountScreenSkeleton(), // Default to loading for other states
    };
  }

  /// Error view with retry button
  Widget _buildErrorView(BuildContext context, AccountError state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 48,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          Text(
            state.message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              context.read<AccountBloc>().add(LoadAccountEvent());
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }

  /// Main content view when account is loaded
  Widget _buildLoadedView(AccountLoaded state) {
    if (state.user == null) {
      return const RequireLoginWidget();
    }

    final user = state.user!;

    return Container(
      color: backgroundSecondary,
      child: CustomScrollView(
        slivers: [
          // Header with user info
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ApiModeBadge(),
                    const SizedBox(height: 4),
                    UserInfoCard(),
                  ],
                ),
              ),
            ),
          ),

          // Main content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Places limit card
                  if (user.isLimit) ...[
                    PlacesLimitCard(placesLimit: user.placesLimit),
                    const SizedBox(height: 12),
                  ],

                  // Actions section
                  _buildSectionHeader('Cài đặt & Tính năng'),
                  const SizedBox(height: 12),
                  ActionList(),
                  const SizedBox(height: 24),

                  // Footer
                  const Center(child: AppVersionWidget()),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build section header
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
