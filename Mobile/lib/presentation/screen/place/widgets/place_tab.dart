import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:trove/core/config/router/app_routes.dart';
import 'package:trove/presentation/bloc/auth/auth_bloc.dart';
import 'package:trove/presentation/bloc/auth/auth_state.dart';

class PlaceFloatingActionButton extends StatelessWidget {
  const PlaceFloatingActionButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState is AuthSuccess) {
          return FloatingActionButton(
            tooltip: 'Đăng địa điểm',
            onPressed: () {
              context.push(AppRoutes.placeCreate);
            },
            child: const FaIcon(FontAwesomeIcons.plus),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
