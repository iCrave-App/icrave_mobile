import 'dart:convert';

class VoiceCallInvite {
  final String callId;
  final String channelName;
  final String? token;
  final String matchId;
  final String callerAgoraUsername;
  final String callerName;
  final String? callerAvatarUrl;
  final int? callerAge;
  final String callerUserId;
  final DateTime timestamp;

  VoiceCallInvite({
    required this.callId,
    required this.channelName,
    required this.matchId,
    required this.callerAgoraUsername,
    required this.callerName,
    required this.callerUserId,
    required this.timestamp,
    this.token,
    this.callerAvatarUrl,
    this.callerAge,
  });

  factory VoiceCallInvite.fromMap(Map<String, dynamic> map) {
    return VoiceCallInvite(
      callId: map['callId']?.toString() ?? '',
      channelName: map['channelName']?.toString() ?? '',
      token: map['token']?.toString(),
      matchId: map['matchId']?.toString() ?? '',
      callerAgoraUsername: map['caller']?['agoraUsername']?.toString() ?? '',
      callerName: map['caller']?['firstName']?.toString() ?? 'Unknown',
      callerAvatarUrl: map['caller']?['avatar']?.toString(),
      callerAge: map['caller']?['age'] is num
          ? (map['caller']['age'] as num).toInt()
          : null,
      callerUserId: map['caller']?['userId']?.toString() ?? '',
      timestamp: DateTime.tryParse(map['timestamp']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'callId': callId,
      'channelName': channelName,
      'token': token,
      'matchId': matchId,
      'caller': {
        'agoraUsername': callerAgoraUsername,
        'firstName': callerName,
        'avatar': callerAvatarUrl,
        'age': callerAge,
        'userId': callerUserId,
      },
      'timestamp': timestamp.toIso8601String(),
    };
  }

  String toJson() => jsonEncode(toMap());
}
