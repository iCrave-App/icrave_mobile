import 'dart:async';

import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/data/message.dart' as app_msg;
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/presentation/utils/utils.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/utilities/date_utilities.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

enum ChatSortFilter {
  recent,
  unread,
  closeby,
  online,
  chatRequests,
}

extension ChatSortFilterExtension on ChatSortFilter {
  String get label {
    switch (this) {
      case ChatSortFilter.recent:
        return 'Recent';
      case ChatSortFilter.unread:
        return 'Unread';
      case ChatSortFilter.closeby:
        return 'Closeby';
      case ChatSortFilter.online:
        return 'Online';
      case ChatSortFilter.chatRequests:
        return 'Chat requests';
    }
  }
}

class ChatController extends GetxController {
  final MatchesService _apiService = Get.find<MatchesService>();
  RxList<PotentialMatch> potentialMatches = <PotentialMatch>[].obs;
  RxList<Map<String, dynamic>> convThreads = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> chatThreads = <Map<String, dynamic>>[].obs;
  final Map<String, PotentialMatch> _profilesCache = {};
  final Set<String> _fetchingOrFailedIds = {};

  final RxString searchQuery = ''.obs;
  final Rx<ChatSortFilter> selectedSortFilter = ChatSortFilter.recent.obs;
  final RxSet<String> starredThreadIds = <String>{}.obs;

  RxBool loadingData = false.obs;
  late AgoraChatService agoraChatService;

  var isLoading = false.obs;
  bool _isFetchingConversations = false;
  Completer<void>? _conversationRefreshCompleter;
  ChatEventHandler? _chatEventHandler;

  List<Map<String, dynamic>> get filteredChatThreads {
    final query = searchQuery.value.trim().toLowerCase();
    List<Map<String, dynamic>> list = chatThreads.where((thread) {
      if (query.isEmpty) return true;
      final pm = thread['pm'] as PotentialMatch?;
      final name = pm?.profile.firstName.toLowerCase() ?? '';
      final msg = (thread['message'] as String? ?? '').toLowerCase();
      final addr = pm?.profile.address.toLowerCase() ?? '';
      return name.contains(query) || msg.contains(query) || addr.contains(query);
    }).toList();

    switch (selectedSortFilter.value) {
      case ChatSortFilter.unread:
        list = list.where((t) => (t['unreadCount'] as int? ?? 0) > 0 || !(t['isRead'] as bool? ?? true)).toList();
        break;
      case ChatSortFilter.closeby:
        list.sort((a, b) {
          final distA = (a['pm'] as PotentialMatch?)?.distance ?? 999999;
          final distB = (b['pm'] as PotentialMatch?)?.distance ?? 999999;
          return distA.compareTo(distB);
        });
        break;
      case ChatSortFilter.online:
        // Prioritize active or matches with recent messages
        list.sort((a, b) {
          final isReadA = a['isRead'] as bool? ?? false;
          final isReadB = b['isRead'] as bool? ?? false;
          return (isReadA == isReadB) ? 0 : (isReadA ? 1 : -1);
        });
        break;
      case ChatSortFilter.chatRequests:
        // Matches or threads with no replies or only 1 message
        list = list.where((t) {
          final unread = t['unreadCount'] as int? ?? 0;
          return unread > 0 || t['latestMessage'] == null;
        }).toList();
        break;
      case ChatSortFilter.recent:
        // Default sorting: keep default timestamp order or prioritize starred
        break;
    }

    // Secondary sort: place starred threads first within current filter
    if (starredThreadIds.isNotEmpty) {
      list.sort((a, b) {
        final convA = a['conversation'] as ChatConversation?;
        final convB = b['conversation'] as ChatConversation?;
        final isStarredA = convA != null && starredThreadIds.contains(convA.id);
        final isStarredB = convB != null && starredThreadIds.contains(convB.id);
        if (isStarredA && !isStarredB) return -1;
        if (!isStarredA && isStarredB) return 1;
        return 0;
      });
    }

    return list;
  }

  void toggleStarThread(String conversationId) {
    if (starredThreadIds.contains(conversationId)) {
      starredThreadIds.remove(conversationId);
    } else {
      starredThreadIds.add(conversationId);
    }
  }

  bool isThreadStarred(String conversationId) {
    return starredThreadIds.contains(conversationId);
  }

  void setSortFilter(ChatSortFilter filter) {
    selectedSortFilter.value = filter;
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  void clearSearchQuery() {
    searchQuery.value = '';
  }

  @override
  void onInit() {
    super.onInit();
    agoraChatService = Get.find<AgoraChatService>();
    _registerChatEventHandler();
    loadInitialData();
  }

  @override
  void onClose() {
    AgoraChatService.client.chatManager
        .removeEventHandler('chat_controller_conversations');
    _conversationRefreshCompleter?.complete();
    _conversationRefreshCompleter = null;
    super.onClose();
  }

  void _registerChatEventHandler() {
    _chatEventHandler = ChatEventHandler(
      onConversationsUpdate: () async {
        print('🔁 [ChatController] onConversationsUpdate received.');
        if (_conversationRefreshCompleter != null &&
            !_conversationRefreshCompleter!.isCompleted) {
          _conversationRefreshCompleter!.complete();
        }

        if (!_isFetchingConversations) {
          await fetchChats();
          mergePotentialMatchesAndChatThreads();
        }
      },
    );

    AgoraChatService.client.chatManager.addEventHandler(
      'chat_controller_conversations',
      _chatEventHandler!,
    );
  }

  fetchNewMatches() async {
    ApiResponse response = await _apiService.loadNewMatches();

    if (response.isSuccess) {
      final matches = response.data['data']
          .map<PotentialMatch>((q) => PotentialMatch.fromJson(q))
          .toList();
      potentialMatches.value = matches;
      for (final match in matches) {
        final id = match.profile.agoraUsername;
        if (id != null && id.isNotEmpty) {
          _profilesCache[id] = match;
        }
      }
    } else {
      showError(response.message ?? "failed to load matches ");
    }
  }

  fetchChats() async {
    if (_isFetchingConversations) {
      print('⏳ [fetchChats] Fetch already in progress, skipping duplicate call.');
      return;
    }

    _isFetchingConversations = true;
    print("🔄 [fetchChats] Starting to fetch conversations...");

    try {
      final loggedIn = await agoraChatService.ensureFreshLogin();
      if (!loggedIn) {
        print('⚠️ Unable to login to Agora Chat before fetching conversations');
        return;
      }

      List<ChatConversation> conversations = [];
      bool fetchedFromServer = false;

      // try {


      //   print('🌐 [fetchChats] Fetching conversations from server...');
      //   conversations = await AgoraChatService.client.chatManager.(pageSize: 50, pageNum: 0);
      //   fetchedFromServer = true;
      //   print(
      //       '🌐 [fetchChats] Server returned ${conversations.length} conversations.');


      // }
try {
  final res = await AgoraChatService.client.chatManager.fetchConversationsByOptions(
    options: ConversationFetchOptions(pageSize: 50), // 1..50
  );
  conversations = res.data;               // List<ChatConversation>
  final nextCursor = res.cursor;          // keep for pagination if you want
  fetchedFromServer = conversations.isNotEmpty;
} 
 on ChatError catch (e) {
        print(
            '⚠️ [fetchChats] fetchConversationsFromServer failed: ${e.code} - ${e.description}');
      } catch (e) {
        print('⚠️ [fetchChats] Unexpected server fetch error: $e');
      }

      if (!fetchedFromServer || conversations.isEmpty) {
        if (!fetchedFromServer) {
          await _waitForConversationRefresh();
        }
        conversations =
            await AgoraChatService.client.chatManager.loadAllConversations();
        print(
            '📄 [fetchChats] Loaded ${conversations.length} conversations from local cache.');
      }

      print("📥 [fetchChats] Loaded ${conversations.length} conversations.");

      var threads = await Future.wait(
        conversations.map((conv) async {
          print("➡️ [fetchChats] Processing conversation: ${conv.id}");

          int unread = await conv.unreadCount();
          ChatMessage? latestMsg = await conv.latestMessage();

          print("   🔔 Unread Count: $unread");
          if (latestMsg != null) {
            print(
                "   📨 Latest Message: ${latestMsg.msgId} | ${latestMsg.body}");
          } else {
            print("   ⚠️ No latest message found.");
          }

          app_msg.Message? mssg;
          if (latestMsg != null) {
            mssg = convertMessage(latestMsg);
            print("   ✅ Converted Message Preview: ${_buildPreviewText(mssg)}");
          }

          return {
            'conversation': conv,
            'unreadCount': unread,
            'latestMessage': mssg
          };
        }).toList(),
      );

      convThreads.value = threads;
      print(
          "✅ [fetchChats] Successfully updated chatThreads with ${convThreads.length} threads.");
    } on PlatformException catch (e) {
      print('❌ [fetchChats] PlatformException: ${e.message}');
    } catch (e) {
      print('❌ [fetchChats] Unexpected error: $e');
    } finally {
      _isFetchingConversations = false;
    }
  }

  Future<void> _waitForConversationRefresh() async {
    if (_conversationRefreshCompleter != null &&
        !_conversationRefreshCompleter!.isCompleted) {
      return _conversationRefreshCompleter!.future;
    }

    print('⏳ [fetchChats] Waiting for conversation update event...');
    final completer = Completer<void>();
    _conversationRefreshCompleter = completer;
    try {
      await completer.future.timeout(const Duration(seconds: 3));
    } on TimeoutException {
      print('⌛ [fetchChats] Conversation update wait timed out.');
    } finally {
      if (!completer.isCompleted) {
        completer.complete();
      }
      if (identical(_conversationRefreshCompleter, completer)) {
        _conversationRefreshCompleter = null;
      }
    }
  }

  void mergePotentialMatchesAndChatThreads() {
    final merged = <Map<String, dynamic>>[];
    final missingIds = <String>[];

    for (final item in convThreads) {
      final conv = item['conversation'] as ChatConversation;
      final pm = _profilesCache[conv.id];
      if (pm == null) {
        if (conv.id != null && conv.id.isNotEmpty && !_fetchingOrFailedIds.contains(conv.id)) {
          missingIds.add(conv.id);
        }
        continue;
      }

      final latest = item['latestMessage'] as app_msg.Message?;
      merged.add({
        ...item,
        'pm': pm,
        'message': _buildPreviewText(latest),
        'isRead': (item['unreadCount'] as int) == 0,
        'timestamp': latest != null ? formatTimestamp(latest.timestamp) : '',
      });
    }

    chatThreads.assignAll(merged); // replaces instead of appending
    _filterOutChattedProfiles();

    if (missingIds.isNotEmpty) {
      _fetchMissingProfilesAndRemerge(missingIds);
    }
  }

  Future<void> _fetchMissingProfilesAndRemerge(List<String> missingIds) async {
    _fetchingOrFailedIds.addAll(missingIds);
    for (final id in missingIds) {
      try {
        print("🌐 [ChatController] Fetching missing profile for Agora username: $id");
        ApiResponse response = await _apiService.getUserProfile(id);
        if (response.isSuccess && response.data != null) {
          final userJson = response.data;
          final Map<String, dynamic> matchJson = {
            "id": "",
            "matchUserId": userJson["_id"] ?? "",
            "interestOverlap": 0,
            "matchScore": 0,
            "questionCompatibility": 0,
            "distance": 0,
            "profile": userJson
          };
          final pm = PotentialMatch.fromJson(matchJson);
          _profilesCache[id] = pm;
          print("✅ [ChatController] Cached profile for $id: ${pm.profile.firstName}");
        }
      } catch (e) {
        print("❌ [ChatController] Failed to fetch missing profile for $id: $e");
      }
    }
    // Re-run the merge with all cached profiles!
    mergePotentialMatchesAndChatThreads();
  }

  void _filterOutChattedProfiles() {
    if (chatThreads.isEmpty || potentialMatches.isEmpty) {
      return;
    }

    final chattedIds = chatThreads
        .map((item) => (item['conversation'] as ChatConversation?)?.id)
        .whereType<String>()
        .toSet();

    if (chattedIds.isEmpty) {
      return;
    }

    potentialMatches.removeWhere((pm) {
      final id = pm.profile.agoraUsername;
      return id != null && chattedIds.contains(id);
    });
  }

  void upsertChatThread(ChatConversation conversation,
      {app_msg.Message? latestMessage, int unreadCount = 0}) {
    final id = conversation.id;
    if (id == null || id.isEmpty) {
      return;
    }

    final pm = _profilesCache[id];
    if (pm == null) {
      return;
    }

    final threadData = {
      'conversation': conversation,
      'pm': pm,
      'unreadCount': unreadCount,
      'latestMessage': latestMessage,
      'message': _buildPreviewText(latestMessage),
      'isRead': unreadCount == 0,
      'timestamp':
          latestMessage != null ? formatTimestamp(latestMessage.timestamp) : '',
    };

    final idx = chatThreads.indexWhere((item) {
      final conv = item['conversation'] as ChatConversation?;
      return conv?.id == id;
    });

    if (idx >= 0) {
      chatThreads[idx] = threadData;
    } else {
      chatThreads.insert(0, threadData);
    }

    _filterOutChattedProfiles();
  }

  loadInitialData() async {
    loadingData.value = true;

    try {
      await fetchNewMatches();
      await fetchChats();
      mergePotentialMatchesAndChatThreads();

      //filter list here
    } catch (e) {
      showError("An error occurred: $e");
    } finally {
      loadingData.value = false;
    }
  }

  Future<app_msg.Message?> loadLastMessage(ChatConversation conversation) async {
    ChatMessage? message = await conversation.latestMessage();
    if (message == null) return null;
    return convertMessage(message);
  }

  void registerMatchProfile(PotentialMatch match) {
    final key = match.profile.agoraUsername;
    if (key.isEmpty) {
      return;
    }

    _profilesCache[key] = match;

    final existingIndex =
        potentialMatches.indexWhere((pm) => pm.profile.agoraUsername == key);
    if (existingIndex == -1) {
      potentialMatches.add(match);
    }

    mergePotentialMatchesAndChatThreads();
  }

  PotentialMatch? findMatchByAgoraUsername(String agoraUsername) {
    final cached = _profilesCache[agoraUsername];
    if (cached != null) {
      return cached;
    }

    final match = potentialMatches
        .firstWhereOrNull((pm) => pm.profile.agoraUsername == agoraUsername);
    if (match != null) {
      _profilesCache[agoraUsername] = match;
    }
    return match;
  }

  String _buildPreviewText(app_msg.Message? message) {
    if (message == null) {
      return 'New match';
    }

    switch (message.type) {
      case app_msg.MessageType.TXT:
        final text = message.text?.trim();
        return text != null && text.isNotEmpty ? text : 'New match';
      case app_msg.MessageType.IMAGE:
        return 'Photo';
      case app_msg.MessageType.FILE:
        final name = message.body['displayName'] as String? ??
            message.body['fileName'] as String?;
        return name != null && name.isNotEmpty ? name : 'File';
      case app_msg.MessageType.VIDEO:
        return 'Video';
      case app_msg.MessageType.VOICE:
        return 'Voice note';
      default:
        final text = message.text;
        if (text != null && text.trim().isNotEmpty) {
          return text.trim();
        }
        return 'New match';
    }
  }
}
