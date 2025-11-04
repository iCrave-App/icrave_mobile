enum MessageDeliveryStatus {
  sending,
  sent,
  delivered,
  read,
  failed
}

class ReadReceipt {
  final String userId;
  final String userName;
  final String? userAvatar;
  final DateTime readAt;

  ReadReceipt({
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.readAt,
  });

  factory ReadReceipt.fromJson(Map<String, dynamic> json) {
    return ReadReceipt(
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      userAvatar: json['userAvatar'] as String?,
      readAt: DateTime.parse(json['readAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'readAt': readAt.toIso8601String(),
    };
  }
}

class GroupMessageStatus {
  final String messageId;
  final List<ReadReceipt> readReceipts;
  final List<String> deliveredTo;
  final MessageDeliveryStatus status;

  GroupMessageStatus({
    required this.messageId,
    required this.readReceipts,
    required this.deliveredTo,
    required this.status,
  });

  factory GroupMessageStatus.fromJson(Map<String, dynamic> json) {
    return GroupMessageStatus(
      messageId: json['messageId'] as String,
      readReceipts: (json['readReceipts'] as List<dynamic>)
          .map((e) => ReadReceipt.fromJson(e as Map<String, dynamic>))
          .toList(),
      deliveredTo: (json['deliveredTo'] as List<dynamic>).cast<String>(),
      status: MessageDeliveryStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => MessageDeliveryStatus.sending,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'messageId': messageId,
      'readReceipts': readReceipts.map((e) => e.toJson()).toList(),
      'deliveredTo': deliveredTo,
      'status': status.toString(),
    };
  }
}