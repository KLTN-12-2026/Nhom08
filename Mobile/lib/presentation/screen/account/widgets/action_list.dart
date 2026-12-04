import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:trove/core/config/api_mode.dart';
import 'package:trove/core/config/router/app_routes.dart';
import 'package:trove/presentation/bloc/api_mode/api_mode_bloc.dart';
import 'package:trove/presentation/bloc/auth/auth_bloc.dart';
import 'package:trove/presentation/bloc/auth/auth_event.dart';
import 'package:trove/presentation/widgets/button/yellow_button.dart';
import 'package:trove/presentation/widgets/button/black_button.dart';
import 'package:trove/presentation/screen/account/widgets/subscription_card.dart';
import 'package:trove/presentation/widgets/snackbar/app_snack.dart';
import '../../../../core/config/themes/app_colors.dart';

class ActionList extends StatelessWidget {
  const ActionList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ApiModeBloc, ApiModeState>(
      builder: (context, apiModeState) {
        final isDevMode = apiModeState.currentMode != ApiMode.production;

        return Column(
          children: [
            // if (isDevMode) ...[
            const SubscriptionCard(),
            const SizedBox(height: 8),
            // ],
            // Premium button
            const SizedBox(height: 8),
            ActionListTile(
              icon: FontAwesomeIcons.penToSquare,
              title: "Xem bài viết của tôi và sửa",
              onTap: () {
                context.push(AppRoutes.accountMyPosts);
              },
            ),
            const SizedBox(height: 8),
            ActionListTile(
              icon: FontAwesomeIcons.heart,
              title: "Địa điểm yêu thích",
              onTap: () {
                context.push(AppRoutes.accountFavorites);
              },
            ),
            const SizedBox(height: 8),
            ActionListTile(
              icon: FontAwesomeIcons.bell,
              title: "Thông báo",
              onTap: () {
                context.push(AppRoutes.announcements);
              },
            ),
            const SizedBox(height: 8),
            ActionListTile(
              icon: FontAwesomeIcons.headset,
              title: "Bạn nghĩ ra tính năng mới? Gửi cho tôi",
              onTap: () {
                context.push(AppRoutes.support);
              },
            ),
            const SizedBox(height: 8),
            ActionListTile(
              icon: FontAwesomeIcons.rightFromBracket,
              title: "Đăng xuất",
              onTap: () {
                _showLogoutDialog(context);
              },
            ),
            const SizedBox(height: 8),
            ActionListTile(
              icon: FontAwesomeIcons.userXmark,
              title: "Xoá tài khoản",
              onTap: () {
                _showDeleteAccountDialog(context);
              },
            ),
            // const SizedBox(height: 8),
            // ActionListTile(
            //   icon: FontAwesomeIcons.key,
            //   title: "Đổi mật khẩu",
            //   onTap: () {
            //     context.push('/account/change-password');
            //   },
            // ),
            // const SizedBox(height: 8),
            // ActionListTile(
            //   icon: FontAwesomeIcons.circleInfo,
            //   title: "Thông tin ứng dụng",
            //   onTap: () {
            //     _showAppInfoDialog(context);
            //   },
            // ),
          ],
        );
      },
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: primaryColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const FaIcon(
                FontAwesomeIcons.rightFromBracket,
                size: 48,
                color: textColor,
              ),
              const SizedBox(height: 16),
              const Text(
                "Xác nhận đăng xuất",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Bạn có chắc chắn muốn đăng xuất?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: YellowButton(
                      text: "Hủy",
                      onPressed: () => Navigator.pop(dialogContext),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: BlackButton(
                      text: "Đăng xuất",
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        context.read<AuthBloc>().add(AuthLogoutRequested());
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: primaryColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const FaIcon(
                FontAwesomeIcons.userXmark,
                size: 48,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              const Text(
                "Xác nhận xoá tài khoản",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: YellowButton(
                      text: "Huỷ",
                      onPressed: () => Navigator.pop(dialogContext),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    flex: 2,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(dialogContext);
                            context
                                .warning('Yêu cầu xoá của bạn đang được xử lý');
                            // TODO: Implement delete account logic
                            // final authBloc = context.read<AuthBloc>();
                            // context.read<AccountBloc>().add(DeleteAccountEvent(authBloc));
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 16,
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              "Xoá tài khoản",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ActionListTile extends StatelessWidget {
  final dynamic icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const ActionListTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundPrimary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        minTileHeight: 0,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: icon is FaIconData
            ? FaIcon(icon as FaIconData, color: textColor, size: 20)
            : Icon(icon as IconData, color: textColor, size: 20),
        title: Text(title, style: const TextStyle(fontSize: 14)),
        subtitle: subtitle != null
            ? Text(subtitle!, style: const TextStyle(fontSize: 14))
            : null,
        onTap: onTap,
      ),
    );
  }
}
