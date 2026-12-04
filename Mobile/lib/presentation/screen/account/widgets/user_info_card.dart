import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:trove/models/user.dart';
import 'package:trove/presentation/bloc/account/account_bloc.dart';
import 'package:trove/core/config/router/app_routes.dart';
import '../../../../core/config/themes/app_colors.dart';

class UserInfoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AccountBloc, AccountState>(
      builder: (context, state) {
        if (state is AccountLoaded) {
          final user = state.user;

          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: backgroundPrimary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _pickAvatarFromGallery(context),
                  child: SizedBox(
                    width: 80,
                    height: 80,
                    child: Stack(
                      children: [
                        // Premium border wrapper
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: user?.isPremium == true
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFFFFD700), // Gold
                                      Color(0xFFFFA500), // Orange gold
                                      Color(0xFFFFD700), // Gold
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                          ),
                          padding: const EdgeInsets.all(3), // Border width
                          child: CircleAvatar(
                            radius:
                                37, // Slightly smaller to account for border
                            backgroundColor: backgroundSecondary,
                            backgroundImage: user?.avatar != null
                                ? NetworkImage(user?.avatar ?? '')
                                : null,
                            child: user?.avatar == null
                                ? const FaIcon(
                                    FontAwesomeIcons.solidUser,
                                    size: 36,
                                    color: textColor,
                                  )
                                : null,
                          ),
                        ),
                        // Small camera icon overlay
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: primaryColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: backgroundPrimary,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _buildDisplayName(user),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.email ?? 'N/A',
                        style: TextStyle(
                          fontSize: 14,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () async {
                    final updated =
                        await context.push<bool>(AppRoutes.accountEditProfile);
                    if (updated == true && context.mounted) {
                      context.read<AccountBloc>().add(LoadAccountEvent());
                    }
                  },
                  icon: const FaIcon(
                    FontAwesomeIcons.solidPenToSquare,
                    color: textColor,
                    size: 20,
                  ),
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Future<void> _pickAvatarFromGallery(BuildContext context) async {
    final ImagePicker picker = ImagePicker();

    try {
      // Pick image from gallery
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null && context.mounted) {
        final File imageFile = File(image.path);

        // Show initial loading message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đang tải ảnh lên...'),
            duration: Duration(seconds: 2),
          ),
        );

        // Dispatch UpdateAvatarEvent to AccountBloc
        // This will upload to Cloudinary first, then update backend
        context.read<AccountBloc>().add(UpdateAvatarEvent(imageFile));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi khi chọn ảnh: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _buildDisplayName(User? user) {
    if (user == null) return 'Unknown User';

    return user.name.isNotEmpty ? user.name : 'User';
  }
}
