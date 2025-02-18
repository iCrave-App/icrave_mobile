import 'dart:convert';

import 'package:icrave_mobile/features/chat/data/message.dart';

enum CallStatus { initiated, ringing, active, ended }


class CallSession extends Message{

  CallStatus callStatus;


  CallSession({required super.id, required super.senderId, required super.receiverId,  required super.type,
  required this.callStatus, required super.channelId, required super.direction});


  factory CallSession.fromJson(String jsonString) {
    final Map<String, dynamic> json = jsonDecode(jsonString);
    return CallSession(
      id: json['callerId'],
      receiverId: json['receiverId'],
      senderId: json['senderId'],
      callStatus: _stringToStatus(json['status']),
      channelId: json['channelId'],
      type: json['type'], direction: MessageDirection.SEND
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'callerId': id,
      'receiverId': receiverId,
      'senderId': senderId,
      'status': _statusToString(callStatus),
      'channelId': channelId,
      'type': type
    };
  }

  String toJsonString() {
    return jsonEncode(toJson());
  }

  static CallStatus _stringToStatus(String status) {
    switch (status) {
      case 'initiated':
        return CallStatus.initiated;
      case 'ringing':
        return CallStatus.ringing;
      case 'active':
        return CallStatus.active;
      case 'ended':
        return CallStatus.ended;
      default:
        return CallStatus.ended;
    }
  }

  static String _statusToString(CallStatus status) {
    switch (status) {
      case CallStatus.initiated:
        return 'initiated';
      case CallStatus.ringing:
        return 'ringing';
      case CallStatus.active:
        return 'active';
      case CallStatus.ended:
        return 'ended';
    }
  }





}