import 'dart:async';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/gift/data/virtual_gift_model.dart';
import 'package:icrave_mobile/features/gift/domain/gift_service.dart';
import 'package:icrave_mobile/features/gift/domain/gift_service_impl.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class GiftController extends GetxController {
  final GiftService _giftService = Get.isRegistered<GiftService>()
      ? Get.find<GiftService>()
      : Get.put<GiftService>(GiftServiceImpl(), permanent: true);

  final RxInt userCoins = 200.obs;
  final RxInt receivedGiftsCount = 0.obs;
  final RxList<VirtualGiftItem> giftsCatalog = <VirtualGiftItem>[].obs;
  final RxList<CoinPackage> coinPackages = <CoinPackage>[].obs;
  final RxString selectedCategory = 'all'.obs;

  final RxBool isLoadingCatalog = false.obs;
  final RxBool isSendingGift = false.obs;
  final Rxn<GiftCelebrationEvent> activeCelebration = Rxn<GiftCelebrationEvent>();

  Timer? _celebrationTimer;

  @override
  void onInit() {
    super.onInit();
    loadCatalog();
    loadWallet();
  }

  @override
  void onClose() {
    _celebrationTimer?.cancel();
    super.onClose();
  }

  Future<void> loadCatalog() async {
    isLoadingCatalog.value = true;
    try {
      final res = await _giftService.getCatalog();
      if (res.data != null && res.data!.isNotEmpty) {
        giftsCatalog.assignAll(res.data!);
      } else {
        giftsCatalog.assignAll(GiftServiceImpl.fallbackCatalog);
      }
    } catch (_) {
      giftsCatalog.assignAll(GiftServiceImpl.fallbackCatalog);
    } finally {
      isLoadingCatalog.value = false;
    }
  }

  Future<void> loadWallet() async {
    try {
      final res = await _giftService.getWallet();
      if (res.data != null) {
        userCoins.value = res.data!.coins;
        receivedGiftsCount.value = res.data!.receivedGiftsCount;
        if (res.data!.coinPackages.isNotEmpty) {
          coinPackages.assignAll(res.data!.coinPackages);
        } else {
          coinPackages.assignAll(GiftServiceImpl.fallbackCoinPackages);
        }
      }
    } catch (_) {}
  }

  List<VirtualGiftItem> get filteredGifts {
    if (selectedCategory.value == 'all') {
      return giftsCatalog;
    }
    return giftsCatalog
        .where((g) => g.category.toLowerCase() == selectedCategory.value.toLowerCase())
        .toList();
  }

  Future<bool> sendGift({
    required String receiverId,
    required String receiverName,
    required String receiverAvatar,
    required VirtualGiftItem gift,
    String? roomId,
    String? message,
  }) async {
    if (userCoins.value < gift.coins) {
      showError("Insufficient coins! You need ${gift.coins} coins, but you have ${userCoins.value}.");
      return false;
    }

    isSendingGift.value = true;
    try {
      final res = await _giftService.sendGift(
        receiverId: receiverId,
        giftId: gift.id,
        roomId: roomId,
        message: message,
      );

      if (!res.error) {
        // Update local coins
        if (res.data != null && res.data!['remainingCoins'] != null) {
          userCoins.value = res.data!['remainingCoins'] as int;
        } else {
          userCoins.value -= gift.coins;
        }

        // Trigger in-app celebratory animation
        final myUser = Get.isRegistered<UserData>() ? Get.find<UserData>() : null;
        final senderName = myUser?.firstName ?? 'You';
        final senderAvatar = (myUser?.pictures != null && myUser!.pictures.isNotEmpty)
            ? myUser.pictures[0].url
            : (myUser?.verificationSelfie ?? '');

        triggerCelebration(
          GiftCelebrationEvent(
            senderName: senderName,
            senderAvatar: senderAvatar,
            receiverName: receiverName,
            receiverAvatar: receiverAvatar,
            gift: gift,
            message: message,
            timestamp: DateTime.now(),
          ),
        );

        showSuccess("Sent ${gift.name} ${gift.icon} to $receiverName! 🎉");
        return true;
      } else {
        showError(res.message ?? "Failed to send gift");
        return false;
      }
    } catch (e) {
      showError("Could not send gift: $e");
      return false;
    } finally {
      isSendingGift.value = false;
    }
  }

  void triggerCelebration(GiftCelebrationEvent event) {
    _celebrationTimer?.cancel();
    activeCelebration.value = event;
    _celebrationTimer = Timer(const Duration(milliseconds: 3800), () {
      activeCelebration.value = null;
    });
  }

  Future<void> topUpCoins(CoinPackage package) async {
    showLoading();
    try {
      final res = await _giftService.topUpCoins(
        packageId: package.id,
        coins: package.coins,
      );
      hideLoading();

      if (!res.error) {
        if (res.data != null && res.data!['newBalance'] != null) {
          userCoins.value = res.data!['newBalance'] as int;
        } else {
          userCoins.value += package.coins;
        }
        showSuccess("Successfully added ${package.coins} coins to your wallet! 🪙");
      } else {
        showError(res.message ?? "Failed to top up coins");
      }
    } catch (e) {
      hideLoading();
      showError("Top up failed: $e");
    }
  }
}
