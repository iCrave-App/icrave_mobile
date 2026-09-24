import 'package:icrave_mobile/features/gift/data/virtual_gift_model.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';

abstract class GiftService {
  Future<ApiResponse<List<VirtualGiftItem>>> getCatalog();
  Future<ApiResponse<WalletModel>> getWallet();
  Future<ApiResponse<Map<String, dynamic>>> sendGift({
    required String receiverId,
    required String giftId,
    String? roomId,
    String? message,
  });
  Future<ApiResponse<Map<String, dynamic>>> topUpCoins({
    required String packageId,
    required int coins,
  });
  Future<ApiResponse<List<GiftTransactionModel>>> getRoomGifts(String roomId);
}
