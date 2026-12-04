import 'dart:convert';
import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/services/service_provider.dart';
import '../models/group_plan.dart';

class GroupPlanService {
  static const String _storageKey = 'trove_group_plans_mock_v1';
  static final GroupPlanService _instance = GroupPlanService._internal();
  factory GroupPlanService() => _instance;
  GroupPlanService._internal();

  List<GroupPlan> _plans = [];
  bool _isInitialized = false;

  /// The local store remains as a development fallback while the BE endpoint
  /// is being rolled out. Once the endpoint is available, all successful
  /// reads/writes use the authenticated API and are shared across devices.
  bool get _remoteEnabled => true;

  Dio get _dio => serviceProvider.apiClient.dio;

  dynamic _payload(dynamic body) {
    if (body is Map<String, dynamic> && body['data'] != null) {
      return body['data'];
    }
    return body;
  }

  GroupPlan _parsePlan(dynamic body) {
    final payload = _payload(body);
    if (payload is! Map<String, dynamic>) {
      throw const FormatException('Invalid group plan response');
    }
    return GroupPlan.fromJson(payload);
  }

  List<GroupPlan> _parsePlans(dynamic body) {
    final payload = _payload(body);
    final raw = payload is Map<String, dynamic>
        ? (payload['data'] ?? payload['plans'] ?? [])
        : payload;
    if (raw is! List) return [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(GroupPlan.fromJson)
        .toList();
  }

  Future<void> init() async {
    if (_isInitialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final dataStr = prefs.getString(_storageKey);
      if (dataStr != null && dataStr.isNotEmpty) {
        final List<dynamic> list = jsonDecode(dataStr);
        _plans = list.map((e) => GroupPlan.fromJson(e)).toList();
      } else {
        _plans = _generateInitialMockPlans();
        await _saveToPrefs();
      }
    } catch (e) {
      debugPrint('⚠️ GroupPlanService init error: $e');
      _plans = _generateInitialMockPlans();
    }
    _isInitialized = true;
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = _plans.map((e) => e.toJson()).toList();
      await prefs.setString(_storageKey, jsonEncode(jsonList));
    } catch (e) {
      debugPrint('⚠️ Failed to save group plans to prefs: $e');
    }
  }

  Future<List<GroupPlan>> getPlans() async {
    if (_remoteEnabled) {
      try {
        final response = await _dio.get('api/v1/group-plans');
        return _parsePlans(response.data);
      } on DioException catch (e) {
        debugPrint(
            '⚠️ GroupPlan API unavailable, using local fallback: ${e.message}');
      }
    }
    await init();
    // Trả về bản sao sắp xếp mới nhất lên đầu
    return List.from(_plans)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<GroupPlan?> getPlanById(String id) async {
    if (_remoteEnabled) {
      try {
        final response = await _dio.get('api/v1/group-plans/$id');
        return _parsePlan(response.data);
      } on DioException catch (e) {
        debugPrint('⚠️ GroupPlan detail API unavailable: ${e.message}');
      }
    }
    await init();
    try {
      return _plans.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<GroupPlan?> getPlanByCode(String code) async {
    if (_remoteEnabled) {
      try {
        final response = await _dio.get(
          'api/v1/group-plans/preview/${code.trim().toUpperCase()}',
        );
        return _parsePlan(response.data);
      } on DioException catch (e) {
        debugPrint('⚠️ GroupPlan code lookup API unavailable: ${e.message}');
      }
    }
    await init();
    final cleanCode = code.trim().toUpperCase();
    try {
      return _plans.firstWhere((p) => p.code.toUpperCase() == cleanCode);
    } catch (_) {
      return null;
    }
  }

  Future<GroupPlan> createPlan({
    required String title,
    required PlanCategoryType category,
    String? description,
    required String creatorName,
    required DateTime scheduledAt,
    String? budgetRange,
    required List<PlanVoteOption> initialOptions,
  }) async {
    if (_remoteEnabled) {
      try {
        final response = await _dio.post('api/v1/group-plans', data: {
          'title': title,
          'category': category.id,
          if (description != null) 'description': description,
          'scheduled_at': scheduledAt.toIso8601String(),
          if (budgetRange != null) 'budget_range': budgetRange,
          'options': initialOptions.map((option) => option.toJson()).toList(),
        });
        return _parsePlan(response.data);
      } on DioException catch (e) {
        debugPrint('⚠️ GroupPlan create API unavailable: ${e.message}');
      }
    }
    await init();

    final randomId = 'plan_${DateTime.now().millisecondsSinceEpoch}';
    final randomDigits = 1000 + Random().nextInt(9000);
    final code = 'TRV-$randomDigits';

    final newPlan = GroupPlan(
      id: randomId,
      code: code,
      title: title,
      category: category,
      description: description,
      creatorName: creatorName,
      scheduledAt: scheduledAt,
      budgetRange: budgetRange,
      status: GroupPlanStatus.voting,
      options: initialOptions.isNotEmpty
          ? initialOptions
          : _getDefaultOptionsForCategory(category),
      createdAt: DateTime.now(),
    );

    _plans.insert(0, newPlan);
    await _saveToPrefs();
    return newPlan;
  }

  Future<GroupPlan> toggleVote({
    required String planId,
    required String optionId,
    required String voterName,
  }) async {
    if (_remoteEnabled) {
      try {
        final response = await _dio.post(
          'api/v1/group-plans/$planId/options/$optionId/vote',
          data: {'voter_name': voterName},
        );
        return _parsePlan(response.data);
      } on DioException catch (e) {
        debugPrint('⚠️ GroupPlan vote API unavailable: ${e.message}');
      }
    }
    await init();
    final index = _plans.indexWhere((p) => p.id == planId);
    if (index == -1) throw Exception('Không tìm thấy kế hoạch');

    final plan = _plans[index];
    if (plan.isFinalized) {
      throw Exception('Kế hoạch đã chốt, không thể bỏ phiếu thêm');
    }

    final updatedOptions = plan.options.map((opt) {
      if (opt.id == optionId) {
        final currentVoters = List<String>.from(opt.voters);
        if (currentVoters.contains(voterName)) {
          currentVoters.remove(voterName);
        } else {
          currentVoters.add(voterName);
        }
        return opt.copyWith(voters: currentVoters);
      }
      return opt;
    }).toList();

    final updatedPlan = plan.copyWith(options: updatedOptions);
    _plans[index] = updatedPlan;
    await _saveToPrefs();
    return updatedPlan;
  }

  Future<GroupPlan> addOption({
    required String planId,
    required String title,
    required String address,
    String? note,
    String? estimatedPrice,
    String? imageUrl,
  }) async {
    if (_remoteEnabled) {
      try {
        final response = await _dio.post(
          'api/v1/group-plans/$planId/options',
          data: {
            'title': title,
            'address': address,
            if (note != null) 'note': note,
            if (estimatedPrice != null) 'estimated_price': estimatedPrice,
            if (imageUrl != null) 'image_url': imageUrl,
          },
        );
        return _parsePlan(response.data);
      } on DioException catch (e) {
        debugPrint('⚠️ GroupPlan option API unavailable: ${e.message}');
      }
    }
    await init();
    final index = _plans.indexWhere((p) => p.id == planId);
    if (index == -1) throw Exception('Không tìm thấy kế hoạch');

    final plan = _plans[index];
    final newOpt = PlanVoteOption(
      id: 'opt_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      address: address,
      note: note,
      estimatedPrice: estimatedPrice,
      imageUrl: imageUrl ??
          'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=500',
      voters: [plan.creatorName],
    );

    final updatedOptions = List<PlanVoteOption>.from(plan.options)..add(newOpt);
    final updatedPlan = plan.copyWith(options: updatedOptions);
    _plans[index] = updatedPlan;
    await _saveToPrefs();
    return updatedPlan;
  }

  Future<GroupPlan> finalizePlan({
    required String planId,
    required String chosenOptionId,
    required String selectionMethod,
  }) async {
    if (_remoteEnabled) {
      try {
        final response = await _dio.post(
          'api/v1/group-plans/$planId/finalize',
          data: {
            'chosen_option_id': chosenOptionId,
            'selection_method': selectionMethod,
          },
        );
        return _parsePlan(response.data);
      } on DioException catch (e) {
        debugPrint('⚠️ GroupPlan finalize API unavailable: ${e.message}');
      }
    }
    await init();
    final index = _plans.indexWhere((p) => p.id == planId);
    if (index == -1) throw Exception('Không tìm thấy kế hoạch');

    final plan = _plans[index];
    final updatedPlan = plan.copyWith(
      status: GroupPlanStatus.finalized,
      chosenOptionId: chosenOptionId,
      selectionMethod: selectionMethod,
    );

    _plans[index] = updatedPlan;
    await _saveToPrefs();
    return updatedPlan;
  }

  Future<void> deletePlan(String planId) async {
    if (_remoteEnabled) {
      try {
        await _dio.delete('api/v1/group-plans/$planId');
        return;
      } on DioException catch (e) {
        debugPrint('⚠️ GroupPlan delete API unavailable: ${e.message}');
      }
    }
    await init();
    _plans.removeWhere((p) => p.id == planId);
    await _saveToPrefs();
  }

  Future<GroupPlan> joinPlan(String code) async {
    if (_remoteEnabled) {
      try {
        final response = await _dio.post(
          'api/v1/group-plans/join/${code.trim().toUpperCase()}',
        );
        return _parsePlan(response.data);
      } on DioException catch (e) {
        debugPrint('⚠️ GroupPlan join API unavailable: ${e.message}');
      }
    }
    final plan = await getPlanByCode(code);
    if (plan == null) throw Exception('Không tìm thấy kế hoạch');
    return plan;
  }

  Future<GroupPlan> leavePlan(String planId) async {
    if (_remoteEnabled) {
      final response = await _dio.post('api/v1/group-plans/$planId/leave');
      return _parsePlan(response.data);
    }
    final plan = await getPlanById(planId);
    if (plan == null) throw Exception('Không tìm thấy kế hoạch');
    return plan;
  }

  Future<List<GroupPlanMember>> getParticipants(String planId) async {
    if (_remoteEnabled) {
      final response = await _dio.get('api/v1/group-plans/$planId/members');
      final payload = _payload(response.data);
      final raw = payload is Map<String, dynamic>
          ? (payload['members'] ?? payload['participants'] ?? [])
          : payload;
      if (raw is List) {
        return raw
            .whereType<Map<String, dynamic>>()
            .map(GroupPlanMember.fromJson)
            .toList();
      }
      return const [];
    }
    final plan = await getPlanById(planId);
    return plan?.participants ?? const [];
  }

  Future<GroupPlan> inviteParticipants({
    required String planId,
    required List<int> userIds,
  }) async {
    if (_remoteEnabled) {
      final response = await _dio.post(
        'api/v1/group-plans/$planId/invite',
        data: {'user_ids': userIds},
      );
      return _parsePlan(response.data);
    }
    final plan = await getPlanById(planId);
    if (plan == null) throw Exception('Không tìm thấy kế hoạch');
    return plan;
  }

  List<PlanVoteOption> _getDefaultOptionsForCategory(
      PlanCategoryType category) {
    switch (category) {
      case PlanCategoryType.dating:
        return [
          PlanVoteOption(
            id: 'opt_1',
            title: 'The Deck Saigon',
            address: 'Thảo Điền, Quận 2',
            estimatedPrice: '350k - 600k / người',
            note: 'Không gian lãng mạn cạnh bờ sông ngắm hoàng hôn',
            imageUrl:
                'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=500',
            voters: ['Bạn'],
          ),
          PlanVoteOption(
            id: 'opt_2',
            title: 'Twilight Sky Bar & Dining',
            address: 'Bến Nghé, Quận 1',
            estimatedPrice: '250k - 450k / người',
            note: 'Rooftop view toàn cảnh thành phố về đêm cực chill',
            imageUrl:
                'https://images.unsplash.com/photo-1578474846511-04ba529f0b88?w=500',
            voters: [],
          ),
        ];
      case PlanCategoryType.classReunion:
        return [
          PlanVoteOption(
            id: 'opt_1',
            title: 'Lẩu Nướng Manwah BBQ',
            address: 'Vạn Hạnh Mall, Quận 10',
            estimatedPrice: '380k / người',
            note: 'Không gian rộng rãi, nhiều bàn ghép cho nhóm 20-30 người',
            imageUrl:
                'https://images.unsplash.com/photo-1544025162-d76694265947?w=500',
            voters: ['Bạn'],
          ),
          PlanVoteOption(
            id: 'opt_2',
            title: 'Nhà Hàng Phố Nướng Beer Garden',
            address: 'Phan Xích Long, Phú Nhuận',
            estimatedPrice: '250k - 350k / người',
            note: 'Không gian mở thoáng đãng, dễ nói chuyện ôn lại kỷ niệm',
            imageUrl:
                'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=500',
            voters: [],
          ),
        ];
      case PlanCategoryType.party:
        return [
          PlanVoteOption(
            id: 'opt_1',
            title: 'Bia Tự Do Quán Nướng',
            address: 'Hoàng Sa, Quận 3',
            estimatedPrice: '200k - 300k / người',
            note: 'Bia thủ công, mồi bén, không khí bao vui',
            imageUrl:
                'https://images.unsplash.com/photo-1514933651103-005eec06c04b?w=500',
            voters: ['Bạn'],
          ),
          PlanVoteOption(
            id: 'opt_2',
            title: 'Haidilao Hotpot',
            address: 'Vincom Đồng Khởi, Quận 1',
            estimatedPrice: '350k - 500k / người',
            note: 'Múa mì, dịch vụ đỉnh cao, ăn no nê tưng bừng',
            imageUrl:
                'https://images.unsplash.com/photo-1563245372-f21724e3856d?w=500',
            voters: [],
          ),
        ];
      default:
        return [
          PlanVoteOption(
            id: 'opt_1',
            title: 'The Coffee House Signature',
            address: 'Nguyễn Thái Học, Quận 1',
            estimatedPrice: '60k - 100k / người',
            note: 'Cà phê trò chuyện thư giãn',
            imageUrl:
                'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=500',
            voters: ['Bạn'],
          ),
          PlanVoteOption(
            id: 'opt_2',
            title: 'Boardgame & PS5 Station',
            address: 'Sư Vạn Hạnh, Quận 10',
            estimatedPrice: '80k - 150k / người',
            note: 'Chơi boardgame giải trí cả nhóm bao vui',
            imageUrl:
                'https://images.unsplash.com/photo-1610890716171-6b1bb98ffd09?w=500',
            voters: [],
          ),
        ];
    }
  }

  List<GroupPlan> _generateInitialMockPlans() {
    return [
      GroupPlan(
        id: 'plan_mock_1',
        code: 'TRV-8921',
        title: 'Họp Lớp 12A3 - Hội Ngộ Thanh Xuân',
        category: PlanCategoryType.classReunion,
        description:
            'Đã 5 năm ra trường rồi cả lớp ơi, cùng nhau tụ họp ăn bữa cơm rồi đi hát hò nhé!',
        creatorName: 'Tuấn Anh (Lớp trưởng)',
        scheduledAt: DateTime.now().add(const Duration(days: 3, hours: 18)),
        budgetRange: '250k - 400k / người',
        status: GroupPlanStatus.voting,
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
        options: [
          PlanVoteOption(
            id: 'opt_1_1',
            title: 'Lẩu Nướng Manwah Vạn Hạnh Mall',
            address: 'Tầng 5 Vạn Hạnh Mall, Quận 10',
            estimatedPrice: '380k / người',
            note: 'Rộng rãi, nhiều món ngon, không gian ấm cúng',
            imageUrl:
                'https://images.unsplash.com/photo-1544025162-d76694265947?w=500',
            voters: ['Tuấn Anh', 'Hương Ly', 'Bảo Nam', 'Minh Trí', 'Thảo Vy'],
          ),
          PlanVoteOption(
            id: 'opt_1_2',
            title: 'Karaoke ICOOL Sư Vạn Hạnh',
            address: '120 Sư Vạn Hạnh, Quận 10',
            estimatedPrice: '150k / người',
            note: 'Phòng VIP hát hò bao phê, có đồ ăn nhẹ',
            imageUrl:
                'https://images.unsplash.com/photo-1516450360452-9312f5e86fc7?w=500',
            voters: ['Bảo Nam', 'Tuấn Anh', 'Khánh Linh'],
          ),
          PlanVoteOption(
            id: 'opt_1_3',
            title: 'Quán Bia Nướng Phố Đêm',
            address: 'Phan Xích Long, Phú Nhuận',
            estimatedPrice: '250k / người',
            note: 'Không gian mở nhộn nhịp, nhiều món nhậu',
            imageUrl:
                'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=500',
            voters: ['Minh Trí', 'Quốc Đạt', 'Hoàng Dũng', 'Tuấn Anh'],
          ),
        ],
      ),
      GroupPlan(
        id: 'plan_mock_2',
        code: 'TRV-5201',
        title: 'Hẹn Hò Kỷ Niệm 1 Năm ❤️',
        category: PlanCategoryType.dating,
        description: 'Kế hoạch buổi tối cuối tuần lãng mạn cho 2 đứa mình.',
        creatorName: 'Bạn',
        scheduledAt: DateTime.now().add(const Duration(days: 2, hours: 19)),
        budgetRange: '500k - 1tr / 2 người',
        status: GroupPlanStatus.voting,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        options: [
          PlanVoteOption(
            id: 'opt_2_1',
            title: 'The Deck Saigon - Thảo Điền',
            address: 'Thảo Điền, Quận 2',
            estimatedPrice: '500k / người',
            note: 'Bàn view sông ngắm hoàng hôn cực lãng mạn',
            imageUrl:
                'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=500',
            voters: ['Bạn', 'Em Yêu'],
          ),
          PlanVoteOption(
            id: 'opt_2_2',
            title: 'Rooftop Chill Bar Landmark 81',
            address: 'Tầng 75 Landmark 81, Bình Thạnh',
            estimatedPrice: '400k / người',
            note: 'Cocktail nhẹ nhàng ngắm toàn cảnh Sài Gòn',
            imageUrl:
                'https://images.unsplash.com/photo-1578474846511-04ba529f0b88?w=500',
            voters: ['Em Yêu'],
          ),
          PlanVoteOption(
            id: 'opt_2_3',
            title: 'Phố Đi Bộ & Ăn Kem Gelato',
            address: 'Nguyễn Huệ, Quận 1',
            estimatedPrice: '100k / người',
            note: 'Đi dạo nhẹ nhàng nắm tay nói chuyện',
            imageUrl:
                'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=500',
            voters: ['Bạn'],
          ),
        ],
      ),
      GroupPlan(
        id: 'plan_mock_3',
        code: 'TRV-3312',
        title: 'Kèo Nhậu & Tám Chuyện Cuối Tuần',
        category: PlanCategoryType.friends,
        description: 'Sau 1 tuần cày việc, tụ họp xả stress nào anh em!',
        creatorName: 'Quốc Bảo',
        scheduledAt: DateTime.now().add(const Duration(days: 1, hours: 20)),
        budgetRange: '150k - 250k / người',
        status: GroupPlanStatus.finalized,
        chosenOptionId: 'opt_3_1',
        selectionMethod: 'majority_vote',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        options: [
          PlanVoteOption(
            id: 'opt_3_1',
            title: 'Bia Tự Do Hoàng Sa',
            address: 'Hoàng Sa, Quận 3',
            estimatedPrice: '200k / người',
            note: 'Đã chốt quán này vì được 6 phiếu áp đảo!',
            imageUrl:
                'https://images.unsplash.com/photo-1514933651103-005eec06c04b?w=500',
            voters: ['Quốc Bảo', 'Tuấn', 'Hùng', 'Trọng', 'Bình', 'Bạn'],
          ),
          PlanVoteOption(
            id: 'opt_3_2',
            title: 'Lẩu Bò Nhà Gỗ',
            address: 'Lý Thái Tổ, Quận 10',
            estimatedPrice: '180k / người',
            note: 'Nồi lẩu đầy ắp thịt thơm ngon',
            imageUrl:
                'https://images.unsplash.com/photo-1563245372-f21724e3856d?w=500',
            voters: ['Tuấn', 'Hùng'],
          ),
        ],
      ),
    ];
  }
}

final groupPlanService = GroupPlanService();
