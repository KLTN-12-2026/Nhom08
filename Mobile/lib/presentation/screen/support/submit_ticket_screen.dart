import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/core/services/service_provider.dart';
import 'package:trove/models/ticket_type.dart';
import 'package:trove/presentation/bloc/ticket/ticket_type_bloc.dart';
import 'package:trove/presentation/bloc/ticket/ticket_type_event.dart';
import 'package:trove/presentation/bloc/ticket/ticket_type_state.dart';
import 'package:trove/presentation/widgets/input/primary_input.dart';
import 'package:trove/presentation/widgets/button/primary_button.dart';
import 'package:trove/presentation/widgets/snackbar/app_snack.dart';

class SubmitTicketScreen extends StatefulWidget {
  const SubmitTicketScreen({Key? key}) : super(key: key);

  @override
  State<SubmitTicketScreen> createState() => _SubmitTicketScreenState();
}

class _SubmitTicketScreenState extends State<SubmitTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _messageController = TextEditingController();

  TicketType? _selectedType;
  bool _submitting = false;
  bool _showTypeError = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      if (_selectedType == null) {
        setState(() => _showTypeError = true);
      }
      return;
    }

    if (_selectedType == null) {
      setState(() => _showTypeError = true);
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      final dio = serviceProvider.apiClient.dio;
      final description = _messageController.text.trim();
      final type = _selectedType!;
      final subject = 'Ticket: ${type.label}';

      final res = await dio.post(
        'api/tickets',
        data: {
          'subject': subject,
          'description': description,
          'type': type.value,
        },
      );

      if (!mounted) return;

      final data = res.data as Map<String, dynamic>?;
      final success = data?['success'] == true;
      if (!success) {
        final msg = data?['message']?.toString() ?? 'Gửi ticket thất bại';
        context.error(msg);
        return;
      }

      context.success('Gửi yêu cầu thành công, mình sẽ xem sớm nhất có thể 👀');
      Navigator.of(context).pop();
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TicketTypeBloc()..add(const TicketTypesRequested()),
      child: Scaffold(
        appBar: AppBar(
          foregroundColor: Colors.black,
          elevation: 0.5,
          title: const Text(
            'Gửi góp ý / ticket',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
        backgroundColor: primaryColor,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bạn nghĩ ra tính năng gì hay ho?',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Gửi cho tôi để cùng làm cho Trove xịn hơn 🐝',
                        style: TextStyle(
                          fontSize: 14,
                          color: textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      BlocBuilder<TicketTypeBloc, TicketTypeState>(
                        builder: (context, state) {
                          if (state is TicketTypeLoading ||
                              state is TicketTypeInitial) {
                            return Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              height: 48,
                              decoration: BoxDecoration(
                                color: backgroundPrimary,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: const [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text('Đang tải loại ticket...'),
                                ],
                              ),
                            );
                          }

                          if (state is TicketTypeError) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.06),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.red.withOpacity(0.3),
                                    ),
                                  ),
                                  child: Text(
                                    state.message,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.red,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                PrimaryButton(
                                  onPressed: () {
                                    context
                                        .read<TicketTypeBloc>()
                                        .add(const TicketTypesRequested());
                                  },
                                  child: const Text('Thử tải lại'),
                                ),
                              ],
                            );
                          }

                          final loaded = state is TicketTypeLoaded
                              ? state.types
                              : <TicketType>[];

                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: primaryColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _showTypeError
                                    ? Colors.red
                                    : primaryBlack.withOpacity(0.15),
                                width: _showTypeError ? 1.5 : 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<TicketType>(
                                value: _selectedType,
                                dropdownColor: primaryColor,
                                hint: const Text(
                                  'Chọn một danh mục',
                                  style: TextStyle(
                                    color: primaryBlack,
                                  ),
                                ),
                                isExpanded: true,
                                icon: const Icon(
                                  Icons.keyboard_arrow_down,
                                  color: primaryBlack,
                                ),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedType = value;
                                    _showTypeError = false;
                                  });
                                },
                                items: loaded
                                    .map(
                                      (t) => DropdownMenuItem<TicketType>(
                                        value: t,
                                        child: Row(
                                          children: [
                                            Text(
                                              t.icon,
                                              style: const TextStyle(
                                                color: primaryBlack,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              t.label,
                                              style: const TextStyle(
                                                color: primaryBlack,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Nội dung',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      PrimaryInput(
                        controller: _messageController,
                        hintText: 'Mô tả ý tưởng, vấn đề hoặc góp ý của bạn...',
                        maxLines: 6,
                        onChanged: (_) {
                          // Cập nhật lại trạng thái để nút Gửi yêu cầu sáng khi hợp lệ
                          setState(() {});
                        },
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Vui lòng nhập nội dung';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Thông tin của bạn sẽ được giữ bí mật. Tôi đọc hết mọi góp ý 🤝',
                        style: TextStyle(
                          fontSize: 12,
                          color: textSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: PrimaryButton(
                          onPressed: _submitting ? null : _submit,
                          color: primaryColor,
                          textColor: Colors.black,
                          child: _submitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.black,
                                  ),
                                )
                              : const Text('Gửi yêu cầu'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
