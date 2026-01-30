import 'package:flutter/material.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/di/service_locator.dart';

abstract class WidgetSate<T extends StatefulWidget, B extends Bloc>
    extends State<T> {
  B? bloc;


  WidgetSate() {
    bloc = serviceLocator<B>();
  }

  @override
  void dispose() {
    bloc?.onDispose();
    super.dispose();
  }
}
