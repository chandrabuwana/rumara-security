import 'package:chucker_flutter/chucker_flutter.dart';
import 'package:flutter/material.dart';

class AppNavigatorKey {
  static final GlobalKey<NavigatorState> navigatorKey = ChuckerFlutter.navigatorKey;
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();
}
