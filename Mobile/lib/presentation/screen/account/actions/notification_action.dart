import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trove/core/config/router/app_routes.dart';
import 'package:trove/presentation/screen/account/widgets/action_list.dart';

class NotificationAction extends StatelessWidget {
  const NotificationAction({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ActionListTile(
      icon: Icons.notification_important_outlined,
      title: "Thông báo",
      subtitle: "Cài đặt thông báo",
      onTap: () {
        context.push(AppRoutes.accountNotifications);
      },
    );
  }
}
