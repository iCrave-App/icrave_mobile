class VirtualGiftItem {
  final String id;
  final String name;
  final String icon;
  final int coins;
  final String category;
  final String rarity;
  final String description;
  final String animationType;

  VirtualGiftItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.coins,
    required this.category,
    required this.rarity,
    required this.description,
    required this.animationType,
  });

  factory VirtualGiftItem.fromJson(Map<String, dynamic> json) {
    return VirtualGiftItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Gift',
      icon: json['icon']?.toString() ?? '🎁',
      coins: json['coins'] is int ? json['coins'] : int.tryParse(json['coins']?.toString() ?? '0') ?? 0,
      category: json['category']?.toString() ?? 'fun',
      rarity: json['rarity']?.toString() ?? 'common',
      description: json['description']?.toString() ?? '',
      animationType: json['animationType']?.toString() ?? 'pop',
    );
  }
}

class CoinPackage {
  final String id;
  final int coins;
  final double priceUsd;
  final String? badge;
  final int? bonusPercentage;

  CoinPackage({
    required this.id,
    required this.coins,
    required this.priceUsd,
    this.badge,
    this.bonusPercentage,
  });

  factory CoinPackage.fromJson(Map<String, dynamic> json) {
    return CoinPackage(
      id: json['id']?.toString() ?? '',
      coins: json['coins'] is int ? json['coins'] : int.tryParse(json['coins']?.toString() ?? '0') ?? 0,
      priceUsd: (json['priceUsd'] is num) ? (json['priceUsd'] as num).toDouble() : 0.99,
      badge: json['badge']?.toString(),
      bonusPercentage: json['bonusPercentage'] is int ? json['bonusPercentage'] : null,
    );
  }
}

class GiftTransactionModel {
  final String id;
  final String senderName;
  final String senderAvatar;
  final String receiverName;
  final String receiverAvatar;
  final String giftName;
  final String giftIcon;
  final int coins;
  final String? message;
  final DateTime createdAt;

  GiftTransactionModel({
    required this.id,
    required this.senderName,
    required this.senderAvatar,
    required this.receiverName,
    required this.receiverAvatar,
    required this.giftName,
    required this.giftIcon,
    required this.coins,
    this.message,
    required this.createdAt,
  });

  factory GiftTransactionModel.fromJson(Map<String, dynamic> json) {
    final senderObj = json['sender'] is Map ? json['sender'] : {};
    final receiverObj = json['receiver'] is Map ? json['receiver'] : {};

    final sPics = senderObj['pictures'] as List?;
    final sFirstPic = (sPics != null && sPics.isNotEmpty) ? sPics[0]['url'] : '';
    final sAvatar = sFirstPic.isNotEmpty ? sFirstPic : (senderObj['verificationSelfie'] ?? '');

    final rPics = receiverObj['pictures'] as List?;
    final rFirstPic = (rPics != null && rPics.isNotEmpty) ? rPics[0]['url'] : '';
    final rAvatar = rFirstPic.isNotEmpty ? rFirstPic : (receiverObj['verificationSelfie'] ?? '');

    return GiftTransactionModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      senderName: senderObj['firstName'] ?? 'Someone',
      senderAvatar: sAvatar ?? '',
      receiverName: receiverObj['firstName'] ?? 'Craver',
      receiverAvatar: rAvatar ?? '',
      giftName: json['giftName'] ?? 'Gift',
      giftIcon: json['giftIcon'] ?? '🎁',
      coins: json['coins'] is int ? json['coins'] : int.tryParse(json['coins']?.toString() ?? '0') ?? 0,
      message: json['message']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class WalletModel {
  final int coins;
  final int receivedGiftsCount;
  final List<GiftTransactionModel> recentSent;
  final List<GiftTransactionModel> recentReceived;
  final List<CoinPackage> coinPackages;

  WalletModel({
    required this.coins,
    required this.receivedGiftsCount,
    required this.recentSent,
    required this.recentReceived,
    required this.coinPackages,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    final sentList = (json['recentSent'] as List?)
            ?.map((e) => GiftTransactionModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    final recList = (json['recentReceived'] as List?)
            ?.map((e) => GiftTransactionModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    final packList = (json['coinPackages'] as List?)
            ?.map((e) => CoinPackage.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    return WalletModel(
      coins: json['coins'] is int ? json['coins'] : int.tryParse(json['coins']?.toString() ?? '200') ?? 200,
      receivedGiftsCount: json['receivedGiftsCount'] is int
          ? json['receivedGiftsCount']
          : int.tryParse(json['receivedGiftsCount']?.toString() ?? '0') ?? 0,
      recentSent: sentList,
      recentReceived: recList,
      coinPackages: packList,
    );
  }
}

class GiftCelebrationEvent {
  final String senderName;
  final String senderAvatar;
  final String receiverName;
  final String receiverAvatar;
  final VirtualGiftItem gift;
  final String? message;
  final DateTime timestamp;

  GiftCelebrationEvent({
    required this.senderName,
    required this.senderAvatar,
    required this.receiverName,
    required this.receiverAvatar,
    required this.gift,
    this.message,
    required this.timestamp,
  });
}
