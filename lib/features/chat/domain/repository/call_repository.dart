import 'package:icrave_mobile/features/chat/data/call.dart';

abstract class CallRepository {

  Future<void> initialize();

  Future<void> startCall(CallSession callSession);

  Future<void> acceptCall(CallSession callSession);

  Future<void> endCall();

}
