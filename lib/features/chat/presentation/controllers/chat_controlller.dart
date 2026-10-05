import 'dart:async';

import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:collection/collection.dart';
import 'package:icrave_mobile/features/chat/data/message.dart' as app_msg;
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/utils/utils.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/utilities/date_utilities.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:icrave_mobile/utils/services/sound_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  final RxSet<String> acceptedRequestIds = <String>{}.obs;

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
        list = list.where((t) {
          final conv = t['conversation'] as ChatConversation?;
          final pm = t['pm'] as PotentialMatch?;
          return isChatRequest(conv?.id, pm);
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

  Future<void> _loadAcceptedRequests() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList('accepted_chat_requests') ?? [];
      acceptedRequestIds.addAll(list);
    } catch (e) {
      // ignore
    }
  }

  bool isChatRequest(String? conversationId, PotentialMatch? pm) {
    if (conversationId == null && pm == null) return false;
    final convId = conversationId ?? '';
    final pmId = pm?.profile.id ?? '';
    final agoraU = pm?.profile.agoraUsername ?? '';

    // If accepted previously
    if (acceptedRequestIds.contains(convId) ||
        (pmId.isNotEmpty && acceptedRequestIds.contains(pmId)) ||
        (agoraU.isNotEmpty && acceptedRequestIds.contains(agoraU))) {
      return false;
    }

    // If part of potential matches from dashboard, it's a mutual match
    final isMutualMatch = potentialMatches.any((p) =>
        (pmId.isNotEmpty && p.profile.id == pmId) ||
        (agoraU.isNotEmpty && p.profile.agoraUsername == agoraU));
    if (isMutualMatch) return false;

    return true;
  }

  Future<void> acceptChatRequest(String conversationId, String? userId) async {
    acceptedRequestIds.add(conversationId);
    if (userId != null && userId.isNotEmpty) acceptedRequestIds.add(userId);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('accepted_chat_requests', acceptedRequestIds.toList());
    } catch (_) {}
    chatThreads.refresh();
  }

  Future<void> declineChatRequest(String conversationId) async {
    try {
      await AgoraChatService.client.chatManager.deleteConversation(conversationId);
      chatThreads.removeWhere((t) => (t['conversation'] as ChatConversation?)?.id == conversationId);
      convThreads.removeWhere((t) => (t['conversation'] as ChatConversation?)?.id == conversationId);
      chatThreads.refresh();
    } catch (e) {
      print('Error declining chat request: $e');
    }
  }

  void cacheProfile(PotentialMatch pm) {
    final agoraU = pm.profile.agoraUsername;
    if (agoraU.isNotEmpty) {
      _profilesCache[agoraU] = pm;
      _profilesCache[agoraU.toLowerCase()] = pm;
    }
    final uid = pm.profile.id;
    if (uid.isNotEmpty) {
      _profilesCache[uid] = pm;
    }
    if (pm.matchUserId.isNotEmpty) {
      _profilesCache[pm.matchUserId] = pm;
    }
    if (pm.id.isNotEmpty) {
      _profilesCache[pm.id] = pm;
    }
  }

  PotentialMatch? getCachedProfile(String? idOrUsername) {
    if (idOrUsername == null || idOrUsername.isEmpty) return null;
    return _profilesCache[idOrUsername] ??
        _profilesCache[idOrUsername.toLowerCase()] ??
        _profilesCache.values.firstWhereOrNull((p) =>
            (p.profile.agoraUsername.isNotEmpty &&
                p.profile.agoraUsername.toLowerCase() == idOrUsername.toLowerCase()) ||
            (p.profile.id.isNotEmpty && p.profile.id == idOrUsername) ||
            (p.matchUserId.isNotEmpty && p.matchUserId == idOrUsername) ||
            (p.id.isNotEmpty && p.id == idOrUsername));
  }

  void _showInAppMessageBanner(String senderUsername, ChatMessage msg) {
    try {
      final currentRoute = Get.currentRoute;
      if (currentRoute == ConversationScreen.path) {
        return;
      }

      final pm = _profilesCache[senderUsername];
      final senderName = pm?.profile.firstName ?? 'Someone';
      String bodyText = 'Sent you a message';
      if (msg.body is ChatTextMessageBody) {
        bodyText = (msg.body as ChatTextMessageBody).content;
      }

      Get.snackbar(
        senderName,
        bodyText,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 4),
        backgroundColor: Colors.white,
        colorText: Colors.black87,
        margin: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        borderRadius: 14.r,
        borderColor: CraveColors.dark_red.withOpacity(0.3),
        borderWidth: 1,
        boxShadows: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        icon: Padding(
          padding: EdgeInsets.only(left: 8.w),
          child: CircleAvatar(
            backgroundColor: CraveColors.dark_red,
            child: Icon(Icons.chat_bubble_outline, color: Colors.white, size: 16.sp),
          ),
        ),
        onTap: (_) {
          if (pm != null) {
            NavigationService().push(
              page: ConversationScreen.path,
              arguments: {'userData': pm},
            );
          }
        },
      );
    } catch (e) {
      print('Error showing in-app banner: $e');
    }
  }

  @override
  void onInit() {
    super.onInit();
    _loadAcceptedRequests();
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
      onMessagesReceived: (List<ChatMessage> messages) async {
        print('🎯 [ChatController] onMessagesReceived: ${messages.length} messages');
        if (_conversationRefreshCompleter != null &&
            !_conversationRefreshCompleter!.isCompleted) {
          _conversationRefreshCompleter!.complete();
        }

        if (!_isFetchingConversations) {
          await fetchChats();
          mergePotentialMatchesAndChatThreads();
        }

        SoundService.instance.playMessageSound();
        for (final m in messages) {
          final sender = m.from;
          if (sender != null && sender.isNotEmpty) {
            _showInAppMessageBanner(sender, m);
          }
        }
      },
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
        cacheProfile(match);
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
      PotentialMatch? pm = getCachedProfile(conv.id);
      final bool needsProfileFetch = pm == null || pm.profile.firstName == "Craver";
      if (needsProfileFetch) {
        if (conv.id.isNotEmpty && !_fetchingOrFailedIds.contains(conv.id)) {
          missingIds.add(conv.id);
        }
        if (pm == null) {
          pm = PotentialMatch(
            id: conv.id,
            matchUserId: conv.id,
            interestOverlap: 0,
            matchScore: 0,
            questionCompatibility: 0,
            distance: 0,
            profile: Profile(
              id: conv.id,
              firstName: "Craver",
              address: "",
              pictures: [],
              agoraUsername: conv.id,
              age: 25,
              bio: "",
            ),
          );
        }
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
    bool anyCached = false;
    for (final id in missingIds) {
      try {
        print("🌐 [ChatController] Fetching missing profile for: $id");
        ApiResponse response = await _apiService.getUserProfile(id);
        if (response.isSuccess && response.data != null) {
          final userJson = response.data;
          final profileMap = (userJson is Map<String, dynamic> && userJson['profile'] is Map<String, dynamic>)
              ? userJson['profile'] as Map<String, dynamic>
              : (userJson is Map<String, dynamic> ? userJson : <String, dynamic>{});

          final String userId = profileMap['_id']?.toString() ?? profileMap['id']?.toString() ?? id;
          final String agoraUser = profileMap['agoraUsername']?.toString() ?? id;

          final Map<String, dynamic> matchJson = {
            "_id": userId,
            "id": userId,
            "matchUserId": userId,
            "interestOverlap": 0,
            "matchScore": 0,
            "questionCompatibility": 0,
            "distance": 0,
            "profile": profileMap
          };
          final pm = PotentialMatch.fromJson(matchJson);
          cacheProfile(pm);
          _profilesCache[id] = pm;
          _profilesCache[id.toLowerCase()] = pm;
          if (agoraUser.isNotEmpty) {
            _profilesCache[agoraUser] = pm;
            _profilesCache[agoraUser.toLowerCase()] = pm;
          }
          anyCached = true;
          print("✅ [ChatController] Cached profile for $id: ${pm.profile.firstName}");
        }
      } catch (e) {
        print("❌ [ChatController] Failed to fetch missing profile for $id: $e");
      }
    }
    if (anyCached) {
      // Re-run the merge with all cached profiles!
      mergePotentialMatchesAndChatThreads();
    }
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

    final pm = getCachedProfile(id);
    if (pm == null || pm.profile.firstName == "Craver") {
      _fetchMissingProfilesAndRemerge([id]);
      if (pm == null) return;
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
      if (Get.isRegistered<DashboardController>()) {
        final dashCtrl = Get.find<DashboardController>();
        for (final m in dashCtrl.potentialMatches) {
          cacheProfile(m);
        }
      }
      await fetchNewMatches();
      await fetchChats();
      mergePotentialMatchesAndChatThreads();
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
    cacheProfile(match);

    final key = match.profile.agoraUsername;
    final existingIndex = potentialMatches.indexWhere((pm) =>
        (key.isNotEmpty && pm.profile.agoraUsername.toLowerCase() == key.toLowerCase()) ||
        (match.profile.id.isNotEmpty && pm.profile.id == match.profile.id));
    if (existingIndex == -1) {
      potentialMatches.add(match);
    } else {
      potentialMatches[existingIndex] = match;
    }

    mergePotentialMatchesAndChatThreads();
  }

  PotentialMatch? findMatchByAgoraUsername(String agoraUsername) {
    final cached = getCachedProfile(agoraUsername);
    if (cached != null) {
      return cached;
    }

    final match = potentialMatches.firstWhereOrNull((pm) =>
        (pm.profile.agoraUsername.isNotEmpty &&
            pm.profile.agoraUsername.toLowerCase() == agoraUsername.toLowerCase()) ||
        pm.profile.id == agoraUsername ||
        pm.matchUserId == agoraUsername);
    if (match != null) {
      cacheProfile(match);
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
