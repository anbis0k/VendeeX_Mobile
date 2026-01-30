@JS()
library stripe;

import 'package:flutter/material.dart';
import 'package:js/js.dart';
import 'package:vendeex_mobile_app/main.dart';
import 'package:vendeex_mobile_app/core/contants.dart';

void redirectToCheckout(BuildContext _) async {
  final stripe = Stripe("${Constants.stripePublishableKey}");
  stripe.redirectToCheckout(CheckoutOptions(

    mode: 'payment',
    successUrl: 'http://localhost:8080/#/success',
    cancelUrl: 'http://localhost:8080/#/cancel',
  ));
}

@JS()
class Stripe {
  external Stripe(String key);

  external redirectToCheckout(CheckoutOptions options);
}

@JS()
@anonymous
class CheckoutOptions {
  external List<LineItem> get lineItems;

  external String get mode;

  external String get successUrl;

  external String get cancelUrl;

  external factory CheckoutOptions({
    List<LineItem> lineItems,
    String mode,
    String successUrl,
    String cancelUrl,
    String sessionId,
  });
}

@JS()
@anonymous
class LineItem {
  external String get price;

  external int get quantity;

  external factory LineItem({String price, int quantity});
}
