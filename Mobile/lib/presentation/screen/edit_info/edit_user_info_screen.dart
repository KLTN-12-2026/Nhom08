import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:trove/presentation/bloc/account/account_bloc.dart';
import 'package:trove/presentation/bloc/bloc_factory.dart';
import 'package:trove/presentation/widgets/input/primary_input.dart';
import 'package:trove/presentation/widgets/button/black_button.dart';
import 'package:trove/presentation/widgets/button/yellow_button.dart';
import '../../../core/config/themes/app_colors.dart';
import '../../widgets/snackbar/app_snack.dart';

import 'package:trove/models/user.dart';

class EditUserInfoScreen extends StatefulWidget {
  const EditUserInfoScreen({Key? key}) : super(key: key);

  @override
  State<EditUserInfoScreen> createState() => _EditUserInfoScreenState();
}

class _EditUserInfoScreenState extends State<EditUserInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  bool _controllersInitialized = false;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(
      ImageSource source, BuildContext contextWithBloc) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (image != null) {
        if (!mounted) return;
        // Use the context that has the AccountBloc provider
        contextWithBloc
            .read<AccountBloc>()
            .add(UpdateAvatarEvent(File(image.path)));
      }
    } catch (e) {
      print('Lỗi chọn ảnh: $e');
      if (mounted) {
        // Use the context that has the AccountBloc provider for error display
        contextWithBloc.error('Lỗi chọn ảnh: $e');
      }
    }
  }

  void _showImageSourceDialog(BuildContext ctx) {
    // Get the context that has the AccountBloc provider (parent of the BlocProvider)
    final contextWithBloc = ctx;

    showModalBottomSheet(
      context: ctx,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Chọn từ thư viện'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.gallery, contextWithBloc);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Chụp ảnh mới'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.camera, contextWithBloc);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Chỉnh sửa thông tin'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocProvider(
        create: (context) =>
            blocFactory.createAccountBloc()..add(LoadAccountEvent()),
        child: BlocConsumer<AccountBloc, AccountState>(
          listener: (context, state) {
            if (state is AccountUpdateSuccess) {
              context.success('Cập nhật thông tin thành công!');
              // Pop với result = true để màn Account biết cần refresh
              Navigator.of(context).pop(true);
            } else if (state is AccountError) {
              context.error(state.message);
            }
          },
          builder: (context, state) {
            // Trong lúc loading, hiển thị skeleton
            if (state is AccountLoading) {
              return const _EditUserInfoSkeleton();
            }

            User? user;
            if (state is AccountLoaded) {
              user = state.user;
            } else if (state is AccountUpdateSuccess) {
              user = state.user;
            } else if (state is AvatarUpdating) {
              user = state.user;
            } else if (state is UserInfoUpdating) {
              user = state.user;
            }

            if (user != null) {
              // Initialize controllers với giá trị hiện tại (chỉ một lần)
              if (!_controllersInitialized) {
                _nameController.text = user.name;
                _phoneController.text = user.phone ?? '';
                _emailController.text = user.email;
                _controllersInitialized = true;
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 20),

                      // Avatar section
                      Center(
                        child: GestureDetector(
                          onTap: () => _showImageSourceDialog(context),
                          child: Stack(
                            children: [
                              // Premium border wrapper
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: user.isPremium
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
                                padding:
                                    const EdgeInsets.all(3), // Border width
                                child: CircleAvatar(
                                  radius:
                                      47, // Slightly smaller to account for border
                                  backgroundColor: backgroundSecondary,
                                  backgroundImage: user.avatar != null
                                      ? NetworkImage(user.avatar!)
                                      : null,
                                  child: user.avatar == null
                                      ? const FaIcon(
                                          FontAwesomeIcons.solidUser,
                                          size: 46,
                                          color: textColor,
                                        )
                                      : null,
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: primaryColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: white, width: 2),
                                  ),
                                  child: const FaIcon(
                                    FontAwesomeIcons.camera,
                                    size: 16,
                                    color: white,
                                  ),
                                ),
                              ),
                              if (state is AvatarUpdating)
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.5),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        color: white,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Name Field
                      PrimaryInput(
                        controller: _nameController,
                        hintText: 'Nhập họ và tên',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Vui lòng nhập họ và tên';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Email Field (read-only)
                      PrimaryInput(
                        controller: _emailController,
                        hintText: 'Email',
                        enabled: false,
                        validator: null,
                      ),

                      const SizedBox(height: 16),

                      // Phone Field
                      PrimaryInput(
                        controller: _phoneController,
                        hintText: 'Nhập số điện thoại',
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            // Basic phone validation
                            if (value.length < 10) {
                              return 'Số điện thoại phải có ít nhất 10 số';
                            }
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 32),

                      // Save Button
                      BlackButton(
                        text: 'Lưu thay đổi',
                        isLoading: state is UserInfoUpdating,
                        onPressed: state is UserInfoUpdating ||
                                state is AvatarUpdating
                            ? null
                            : () {
                                if (_formKey.currentState!.validate()) {
                                  context.read<AccountBloc>().add(
                                        UpdateUserInfoEvent(
                                          name: _nameController.text.trim(),
                                          phone: _phoneController.text
                                                  .trim()
                                                  .isEmpty
                                              ? null
                                              : _phoneController.text.trim(),
                                        ),
                                      );
                                }
                              },
                      ),

                      const SizedBox(height: 16),

                      // Change Password Button
                      YellowButton(
                        text: 'Đổi mật khẩu',
                        onPressed: () {
                          // TODO: Navigate to change password screen
                          context.warning('Chức năng đang phát triển');
                        },
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state is AccountError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(state.message),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<AccountBloc>().add(LoadAccountEvent());
                      },
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              );
            }

            return const Center(
              child: Text('Không có dữ liệu'),
            );
          },
        ),
      ),
    );
  }
}

class _EditUserInfoSkeleton extends StatelessWidget {
  const _EditUserInfoSkeleton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),

          // Avatar skeleton
          Center(
            child: Stack(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: backgroundSecondary,
                    shape: BoxShape.circle,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: backgroundSecondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Name field skeleton
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: backgroundPrimary,
              borderRadius: BorderRadius.circular(8),
            ),
          ),

          const SizedBox(height: 16),

          // Email field skeleton
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: backgroundSecondary,
              borderRadius: BorderRadius.circular(8),
            ),
          ),

          const SizedBox(height: 16),

          // Phone field skeleton
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: backgroundPrimary,
              borderRadius: BorderRadius.circular(8),
            ),
          ),

          const SizedBox(height: 32),

          // Button skeleton
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: backgroundSecondary,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      ),
    );
  }
}
