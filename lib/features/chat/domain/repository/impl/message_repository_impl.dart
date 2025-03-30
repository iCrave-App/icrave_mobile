import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/features/chat/domain/db/message_local_db.dart';
import 'package:icrave_mobile/features/chat/domain/repository/message_repository.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';



class MessageRepositoryImpl implements MessageRepository {
  final LocalDatabase localDB = LocalDatabase();
  final Api api;

  MessageRepositoryImpl(this.api);

  @override
  Future<void> cacheMessages(List<Message> messages) async {
    try {
      await localDB.insertMessages(messages);
    } catch (e) {
      print('Failed to cache messages: $e');
    }
  }

  @override
  Future<List<Message>?> getLocalMessages(String channelId) async {
    try {
      return await localDB.getMessages(channelId);
    } catch (e) {
      print('Failed to load local messages: $e');
      return null;
    }
  }

  @override
  fetchRtmToken(String userId) async{
    try {
      return await api.dio!.get(CraveEndpoints.fetchRTMToken, queryParameters: {'receiverId': userId});
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }
}

