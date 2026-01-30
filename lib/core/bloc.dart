import 'dart:async';

import 'package:vendeex_mobile_app/core/app_state.dart';



abstract class Bloc {
  final StreamController<AppState> streamController =
      StreamController<AppState>.broadcast();

  void onDispose() {
    streamController.close();
  }
}
