import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';

class GroupTriviaWidget extends StatefulWidget {
  final String roomId;
  const GroupTriviaWidget({super.key, required this.roomId});

  @override
  State<GroupTriviaWidget> createState() => _GroupTriviaWidgetState();
}

class _GroupTriviaWidgetState extends State<GroupTriviaWidget> {
  final Api _api = Get.find<Api>();
  bool _isLoading = true;
  Timer? _pollTimer;

  // Trivia Data State
  String? _questionText;
  List<String> _options = [];
  DateTime? _expiresAt;
  bool _userHasAnswered = false;
  int? _correctAnswerIndex;
  int? _selectedAnswerIndex;
  List<Map<String, dynamic>> _leaderboard = [];

  @override
  void initState() {
    super.initState();
    _fetchTrivia();
    // Poll trivia updates every 4 seconds
    _pollTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      _fetchTrivia();
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchTrivia() async {
    try {
      final response = await _api.dio.get('/chat-rooms/${widget.roomId}/trivia');
      if (response.statusCode == 200) {
        final data = response.data['data'];
        if (mounted) {
          setState(() {
            _questionText = data['questionText'];
            _options = List<String>.from(data['options']);
            _expiresAt = DateTime.parse(data['expiresAt']);
            _userHasAnswered = data['userHasAnswered'] == true;
            _leaderboard = List<Map<String, dynamic>>.from(data['leaderboard']);
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print("Error fetching room trivia: $e");
    }
  }

  Future<void> _submitAnswer(int optionIndex) async {
    if (_userHasAnswered) return;
    setState(() {
      _selectedAnswerIndex = optionIndex;
    });

    try {
      final response = await _api.dio.post(
        '/chat-rooms/${widget.roomId}/trivia/answer',
        data: {'answerIndex': optionIndex},
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data['data'];
        if (mounted) {
          setState(() {
            _userHasAnswered = true;
            _correctAnswerIndex = data['correctAnswerIndex'];
            _leaderboard = List<Map<String, dynamic>>.from(data['leaderboard']);
          });
        }
      }
    } catch (e) {
      print("Error submitting trivia answer: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        color: const Color(0xFF1E1E1E),
        child: const Center(
          child: CircularProgressIndicator(color: Colors.red),
        ),
      );
    }

    if (_questionText == null) {
      return const SizedBox.shrink();
    }

    final isExpired = _expiresAt != null && _expiresAt!.isBefore(DateTime.now());

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F2E),
        border: Border(bottom: BorderSide(color: Colors.grey[800]!, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.psychology, color: Colors.amber),
                  SizedBox(width: 6.w),
                  Text(
                    "Multiplayer Trivia Match",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (_expiresAt != null && !isExpired)
                TweenAnimationBuilder<Duration>(
                  duration: _expiresAt!.difference(DateTime.now()),
                  tween: Tween(begin: _expiresAt!.difference(DateTime.now()), end: Duration.zero),
                  builder: (context, value, child) {
                    final seconds = value.inSeconds;
                    return Text(
                      "${seconds}s left",
                      style: TextStyle(
                        color: seconds < 10 ? Colors.redAccent : Colors.grey[400],
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            _questionText!,
            style: TextStyle(
              color: Colors.white,
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12.h),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _options.length,
            itemBuilder: (context, idx) {
              final option = _options[idx];
              Color btnColor = const Color(0xFF2E2E3E);
              Color txtColor = Colors.white;

              if (_userHasAnswered || isExpired) {
                if (idx == _correctAnswerIndex) {
                  btnColor = Colors.green;
                  txtColor = Colors.white;
                } else if (idx == _selectedAnswerIndex) {
                  btnColor = Colors.redAccent;
                  txtColor = Colors.white;
                }
              }

              return Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: GestureDetector(
                  onTap: (_userHasAnswered || isExpired) ? null : () => _submitAnswer(idx),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                    decoration: BoxDecoration(
                      color: btnColor,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: (_selectedAnswerIndex == idx) ? Colors.redAccent : Colors.white12,
                      ),
                    ),
                    child: Text(
                      option,
                      style: TextStyle(color: txtColor, fontSize: 13.sp),
                    ),
                  ),
                ),
              );
            },
          ),
          if (_leaderboard.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Text(
              "Room Scoreboard:",
              style: TextStyle(color: Colors.grey[400], fontSize: 12.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4.h),
            Wrap(
              spacing: 6.w,
              runSpacing: 4.h,
              children: _leaderboard.map((item) {
                final isCorrect = item['isCorrect'] == true;
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: isCorrect ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(color: isCorrect ? Colors.green : Colors.red),
                  ),
                  child: Text(
                    "${item['username']}",
                    style: TextStyle(color: Colors.white, fontSize: 11.sp),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
