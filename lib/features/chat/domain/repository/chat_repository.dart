import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';


abstract class ChatRepository {

  fetchRtcToken(String receiverId);
  fetchRtmToken();
  notifyDirectMessage(String recipientId, String message);
}

