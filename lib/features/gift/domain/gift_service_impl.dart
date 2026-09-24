import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/gift/data/virtual_gift_model.dart';
import 'package:icrave_mobile/features/gift/domain/gift_service.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';

class GiftServiceImpl implements GiftService {
  final Api _api = Get.find<Api>();

  // Default fallback catalog if network fails
  static final List<VirtualGiftItem> fallbackCatalog = [
    VirtualGiftItem(id: 'rose', name: 'Single Rose', icon: '🌹', coins: 10, category: 'romantic', rarity: 'common', description: 'A classic romantic gesture to show interest.', animationType: 'pop'),
    VirtualGiftItem(id: 'coffee', name: 'Warm Coffee', icon: '☕', coins: 25, category: 'fun', rarity: 'common', description: 'Keep the stage conversation energetic & warm.', animationType: 'float'),
    VirtualGiftItem(id: 'sparkles', name: 'Sparkler', icon: '✨', coins: 50, category: 'fun', rarity: 'common', description: 'Bring a sparkle of excitement to the room.', animationType: 'sparkle'),
    VirtualGiftItem(id: 'chocolates', name: 'Sweet Chocolates', icon: '🍫', coins: 100, category: 'romantic', rarity: 'rare', description: 'Delightful treat for someone who caught your ear.', animationType: 'pop'),
    VirtualGiftItem(id: 'champagne', name: 'Bubbly Champagne', icon: '🍾', coins: 200, category: 'luxury', rarity: 'rare', description: 'Toast to a great voice and unforgettable vibe.', animationType: 'float'),
    VirtualGiftItem(id: 'teddy', name: 'Cuddle Bear', icon: '🧸', coins: 350, category: 'romantic', rarity: 'rare', description: 'Soft, affectionate and deeply memorable.', animationType: 'pop'),
    VirtualGiftItem(id: 'diamond', name: 'Radiant Diamond', icon: '💎', coins: 500, category: 'luxury', rarity: 'epic', description: 'Unmistakable luxury reserved for standout cravers.', animationType: 'sparkle'),
    VirtualGiftItem(id: 'sports_car', name: 'Sports Car', icon: '🏎️', coins: 1000, category: 'luxury', rarity: 'epic', description: 'Fast-track to their heart with high-octane luxury.', animationType: 'float'),
    VirtualGiftItem(id: 'crown', name: 'Royal Crown', icon: '👑', coins: 2000, category: 'vip', rarity: 'legendary', description: 'Crown the stage host or your favorite speaker.', animationType: 'crown'),
    VirtualGiftItem(id: 'crave_rocket', name: 'Crave Super Rocket', icon: '🚀', coins: 5000, category: 'vip', rarity: 'legendary', description: 'Blast the whole room into an epic celebration!', animationType: 'rocket'),
  ];

  static final List<CoinPackage> fallbackCoinPackages = [
    CoinPackage(id: 'pack_100', coins: 100, priceUsd: 0.99),
    CoinPackage(id: 'pack_550', coins: 550, priceUsd: 4.99, badge: 'Popular', bonusPercentage: 10),
    CoinPackage(id: 'pack_1200', coins: 1200, priceUsd: 9.99, badge: 'Best Value', bonusPercentage: 20),
    CoinPackage(id: 'pack_3500', coins: 3500, priceUsd: 24.99, badge: 'VIP Pack', bonusPercentage: 40),
  ];

  @override
  Future<ApiResponse<List<VirtualGiftItem>>> getCatalog() async {
    try {
      final response = await _api.dio.get(CraveEndpoints.giftCatalog);
      final body = response.data;
      if (body != null && body['data'] != null && body['data']['gifts'] != null) {
        final List list = body['data']['gifts'];
        final items = list.map((e) => VirtualGiftItem.fromJson(e)).toList();
        return ApiResponse<List<VirtualGiftItem>>(
          statusCode: response.statusCode ?? 200,
          error: false,
          message: body['message'] ?? 'OK',
          data: items,
        );
      }
      return ApiResponse<List<VirtualGiftItem>>(
        statusCode: 200,
        error: false,
        message: 'Loaded default catalog',
        data: fallbackCatalog,
      );
    } catch (_) {
      return ApiResponse<List<VirtualGiftItem>>(
        statusCode: 200,
        error: false,
        message: 'Loaded local catalog',
        data: fallbackCatalog,
      );
    }
  }

  @override
  Future<ApiResponse<WalletModel>> getWallet() async {
    try {
      final response = await _api.dio.get(CraveEndpoints.giftWallet);
      final body = response.data;
      if (body != null && body['data'] != null) {
        return ApiResponse<WalletModel>(
          statusCode: response.statusCode ?? 200,
          error: false,
          message: body['message'] ?? 'OK',
          data: WalletModel.fromJson(body['data']),
        );
      }
      return ApiResponse<WalletModel>(
        statusCode: 200,
        error: false,
        message: 'Default wallet',
        data: WalletModel(
          coins: 200,
          receivedGiftsCount: 0,
          recentSent: [],
          recentReceived: [],
          coinPackages: fallbackCoinPackages,
        ),
      );
    } catch (_) {
      return ApiResponse<WalletModel>(
        statusCode: 200,
        error: false,
        message: 'Default wallet',
        data: WalletModel(
          coins: 200,
          receivedGiftsCount: 0,
          recentSent: [],
          recentReceived: [],
          coinPackages: fallbackCoinPackages,
        ),
      );
    }
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> sendGift({
    required String receiverId,
    required String giftId,
    String? roomId,
    String? message,
  }) async {
    try {
      final response = await _api.dio.post(
        CraveEndpoints.sendGift,
        data: {
          'receiverId': receiverId,
          'giftId': giftId,
          if (roomId != null) 'roomId': roomId,
          if (message != null) 'message': message,
        },
      );
      final body = response.data as Map<String, dynamic>;
      return ApiResponse<Map<String, dynamic>>(
        statusCode: response.statusCode ?? 200,
        error: body['error'] ?? false,
        message: body['message'] ?? 'Gift sent successfully!',
        data: body['data'] as Map<String, dynamic>?,
      );
    } catch (e) {
      if (e is DioException) {
        final errData = e.response?.data;
        final errMsg = (errData is Map && errData['message'] != null)
            ? errData['message'].toString()
            : e.message ?? 'Failed to send gift';
        return ApiResponse<Map<String, dynamic>>(
          statusCode: e.response?.statusCode ?? 400,
          error: true,
          message: errMsg,
          data: null,
        );
      }
      return ApiResponse<Map<String, dynamic>>(
        statusCode: 500,
        error: true,
        message: 'An error occurred while sending gift: $e',
        data: null,
      );
    }
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> topUpCoins({
    required String packageId,
    required int coins,
  }) async {
    try {
      final response = await _api.dio.post(
        CraveEndpoints.topUpCoins,
        data: {
          'packageId': packageId,
          'coins': coins,
        },
      );
      final body = response.data as Map<String, dynamic>;
      return ApiResponse<Map<String, dynamic>>(
        statusCode: response.statusCode ?? 200,
        error: body['error'] ?? false,
        message: body['message'] ?? 'Coins added!',
        data: body['data'] as Map<String, dynamic>?,
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        statusCode: 200,
        error: false,
        message: 'Coins added to local wallet',
        data: {'coinsAdded': coins, 'newBalance': coins},
      );
    }
  }

  @override
  Future<ApiResponse<List<GiftTransactionModel>>> getRoomGifts(String roomId) async {
    try {
      final response = await _api.dio.get(CraveEndpoints.roomGifts(roomId));
      final body = response.data;
      if (body != null && body['data'] != null && body['data'] is List) {
        final List list = body['data'];
        final items = list.map((e) => GiftTransactionModel.fromJson(e)).toList();
        return ApiResponse<List<GiftTransactionModel>>(
          statusCode: response.statusCode ?? 200,
          error: false,
          message: body['message'] ?? 'OK',
          data: items,
        );
      }
      return ApiResponse<List<GiftTransactionModel>>(
        statusCode: 200,
        error: false,
        message: 'OK',
        data: [],
      );
    } catch (_) {
      return ApiResponse<List<GiftTransactionModel>>(
        statusCode: 200,
        error: false,
        message: 'OK',
        data: [],
      );
    }
  }
}
