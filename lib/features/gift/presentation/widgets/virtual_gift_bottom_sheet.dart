import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/gift/data/virtual_gift_model.dart';
import 'package:icrave_mobile/features/gift/presentation/controllers/gift_controller.dart';
import 'package:icrave_mobile/features/gift/presentation/widgets/coin_topup_sheet.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';

class GiftRecipient {
  final String id;
  final String name;
  final String avatar;
  final String role; // 'Host' | 'Speaker' | 'Craver'

  GiftRecipient({
    required this.id,
    required this.name,
    required this.avatar,
    this.role = 'Speaker',
  });
}

class VirtualGiftBottomSheet extends StatefulWidget {
  final List<GiftRecipient> recipients;
  final String? initialRecipientId;
  final String? roomId;

  const VirtualGiftBottomSheet({
    super.key,
    required this.recipients,
    this.initialRecipientId,
    this.roomId,
  });

  static void show(
    BuildContext context, {
    required List<GiftRecipient> recipients,
    String? initialRecipientId,
    String? roomId,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VirtualGiftBottomSheet(
        recipients: recipients,
        initialRecipientId: initialRecipientId,
        roomId: roomId,
      ),
    );
  }

  @override
  State<VirtualGiftBottomSheet> createState() => _VirtualGiftBottomSheetState();
}

class _VirtualGiftBottomSheetState extends State<VirtualGiftBottomSheet> {
  late final GiftController giftCtrl;
  late GiftRecipient selectedRecipient;
  VirtualGiftItem? selectedGift;
  final TextEditingController _msgCtrl = TextEditingController();

  final List<String> categories = ['all', 'romantic', 'luxury', 'fun', 'vip'];

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<GiftController>()) {
      Get.put(GiftController(), permanent: true);
    }
    giftCtrl = Get.find<GiftController>();

    if (widget.recipients.isNotEmpty) {
      if (widget.initialRecipientId != null) {
        selectedRecipient = widget.recipients.firstWhere(
          (r) => r.id == widget.initialRecipientId,
          orElse: () => widget.recipients.first,
        );
      } else {
        selectedRecipient = widget.recipients.first;
      }
    } else {
      selectedRecipient = GiftRecipient(id: '', name: 'Craver', avatar: '');
    }

    giftCtrl.loadWallet();
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      decoration: BoxDecoration(
        color: const Color(0xFF140D11),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        border: Border.all(
          color: CraveColors.primaryColor.withOpacity(0.35),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: EdgeInsets.only(top: 10.h, bottom: 6.h),
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),

          // Header: Recipient & Coins Wallet
          _buildHeader(context),
          Divider(color: Colors.white12, height: 1.h),

          // Category Chips Bar
          _buildCategoryChips(),

          // Gifts Grid
          Expanded(
            child: _buildGiftsGrid(),
          ),

          // Bottom Bar (Selected Gift Summary & Send Button)
          _buildBottomAction(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          // Recipient Avatar & Dropdown / Title
          Expanded(
            child: widget.recipients.length > 1
                ? _buildRecipientSelector()
                : _buildSingleRecipientInfo(),
          ),

          // Coin Wallet Chip
          GestureDetector(
            onTap: () => CoinTopUpSheet.show(context),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: const Color(0xFF26191E),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: Colors.amber.withOpacity(0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("🪙", style: TextStyle(fontSize: 14)),
                  SizedBox(width: 5.w),
                  Obx(() => Text(
                        "${giftCtrl.userCoins.value}",
                        style: TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.sp,
                        ),
                      )),
                  SizedBox(width: 6.w),
                  Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.amber,
                    ),
                    child: const Icon(Icons.add, color: Colors.black, size: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSingleRecipientInfo() {
    return Row(
      children: [
        _buildAvatar(selectedRecipient.avatar, radius: 18),
        SizedBox(width: 8.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Gift to ${selectedRecipient.name}",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
              ),
            ),
            Text(
              selectedRecipient.role,
              style: TextStyle(color: CraveColors.primaryColor, fontSize: 11.sp),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecipientSelector() {
    return SizedBox(
      height: 42.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: widget.recipients.length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final r = widget.recipients[index];
          final isSelected = r.id == selectedRecipient.id;

          return GestureDetector(
            onTap: () => setState(() => selectedRecipient = r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: isSelected ? CraveColors.primaryColor.withOpacity(0.25) : Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: isSelected ? CraveColors.primaryColor : Colors.white12,
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildAvatar(r.avatar, radius: 13),
                  SizedBox(width: 6.w),
                  Text(
                    r.name,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvatar(String url, {double radius = 16}) {
    if (url.isEmpty) {
      return CircleAvatar(
        radius: radius.r,
        backgroundColor: CraveColors.dark_red,
        child: Icon(Icons.person, color: Colors.white, size: radius),
      );
    }
    return CircleAvatar(
      radius: radius.r,
      backgroundColor: Colors.transparent,
      backgroundImage: CachedNetworkImageProvider(url),
    );
  }

  Widget _buildCategoryChips() {
    return Container(
      height: 38.h,
      margin: EdgeInsets.symmetric(vertical: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Obx(() {
        final current = giftCtrl.selectedCategory.value;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          separatorBuilder: (_, __) => SizedBox(width: 8.w),
          itemBuilder: (context, index) {
            final cat = categories[index];
            final isSelected = current == cat;
            final label = cat[0].toUpperCase() + cat.substring(1);

            return ChoiceChip(
              label: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white60,
                  fontSize: 12.sp,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
              selected: isSelected,
              selectedColor: CraveColors.primaryColor,
              backgroundColor: Colors.white.withOpacity(0.06),
              showCheckmark: false,
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              onSelected: (selected) {
                if (selected) giftCtrl.selectedCategory.value = cat;
              },
            );
          },
        );
      }),
    );
  }

  Widget _buildGiftsGrid() {
    return Obx(() {
      final gifts = giftCtrl.filteredGifts;
      if (gifts.isEmpty) {
        return Center(
          child: Text(
            "No gifts found in this category",
            style: TextStyle(color: Colors.white60, fontSize: 13.sp),
          ),
        );
      }

      return GridView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 10.w,
          mainAxisSpacing: 10.h,
          childAspectRatio: 0.85,
        ),
        itemCount: gifts.length,
        itemBuilder: (context, index) {
          final gift = gifts[index];
          final isSelected = selectedGift?.id == gift.id;

          return GestureDetector(
            onTap: () => setState(() => selectedGift = gift),
            child: Container(
              decoration: BoxDecoration(
                color: isSelected ? CraveColors.primaryColor.withOpacity(0.2) : const Color(0xFF1E1418),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: isSelected
                      ? CraveColors.primaryColor
                      : _getRarityBorderColor(gift.rarity),
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: CraveColors.primaryColor.withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(gift.icon, style: const TextStyle(fontSize: 34)),
                  SizedBox(height: 6.h),
                  Text(
                    gift.name,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text("🪙", style: TextStyle(fontSize: 10)),
                        SizedBox(width: 3.w),
                        Text(
                          "${gift.coins}",
                          style: TextStyle(
                            color: Colors.amber,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Color _getRarityBorderColor(String rarity) {
    switch (rarity.toLowerCase()) {
      case 'legendary':
        return Colors.amber.withOpacity(0.5);
      case 'epic':
        return Colors.purpleAccent.withOpacity(0.4);
      case 'rare':
        return Colors.blueAccent.withOpacity(0.3);
      default:
        return Colors.white10;
    }
  }

  Widget _buildBottomAction(BuildContext context) {
    final gift = selectedGift;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1418),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        border: Border.all(color: Colors.white10),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (gift != null) ...[
              Row(
                children: [
                  Text(gift.icon, style: const TextStyle(fontSize: 22)),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      "${gift.name} (${gift.coins} Coins) - ${gift.description}",
                      style: TextStyle(color: Colors.white70, fontSize: 11.sp),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
            ],
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: "Add a warm note (optional)...",
                      hintStyle: const TextStyle(color: Colors.white30, fontSize: 12),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.06),
                      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Obx(() {
                  final isSending = giftCtrl.isSendingGift.value;
                  return ElevatedButton(
                    onPressed: (gift == null || isSending)
                        ? null
                        : () async {
                            final success = await giftCtrl.sendGift(
                              receiverId: selectedRecipient.id,
                              receiverName: selectedRecipient.name,
                              receiverAvatar: selectedRecipient.avatar,
                              gift: gift,
                              roomId: widget.roomId,
                              message: _msgCtrl.text.trim().isNotEmpty ? _msgCtrl.text.trim() : null,
                            );
                            if (success && mounted) {
                              Navigator.pop(context);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CraveColors.primaryColor,
                      disabledBackgroundColor: Colors.white12,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
                    ),
                    child: isSending
                        ? SizedBox(
                            width: 16.w,
                            height: 16.h,
                            child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text("🎁", style: TextStyle(fontSize: 16)),
                              SizedBox(width: 6.w),
                              Text(
                                "Send Gift",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.sp,
                                ),
                              ),
                            ],
                          ),
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
