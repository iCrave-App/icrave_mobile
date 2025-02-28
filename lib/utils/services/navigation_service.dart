import 'package:flutter/material.dart';
import 'package:icrave_mobile/features/profile/presentation/profile_screen.dart';
import 'package:icrave_mobile/utils/widgets/swipe_up_page_route.dart';

class NavigationService {
  NavigationService._privateConstructor();

  static final NavigationService _instance =
  NavigationService._privateConstructor();

  factory NavigationService() {
    return _instance;
  }

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  Future<void> push<T>({
    required String page,
    T? arguments,
  }) async {
    navigatorKey.currentState?.pushNamed(
      page,
      arguments: arguments,
    );
  }

  Future<void> pushWithAnimUp<T>({
    required Widget page,
  }) async {
    navigatorKey.currentState?.push(
      SwipeUpPageRoute(page: page),
    );

  }

  Future<void> pushReplacement<T>({
    required String page,
    T? arguments,
  }) async {
    navigatorKey.currentState?.pushReplacementNamed(
      page,
      arguments: arguments,
    );
  }

  Future<void> pushUntil<T>({
    required String page,
    T? arguments,
  }) async {
    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      page,
          (Route<dynamic> route) => false, // Remove all routes below the new route
      arguments: arguments,
    );
  }

  void pop<T>([T? result]) {
    navigatorKey.currentState?.pop(result);
  }
}
