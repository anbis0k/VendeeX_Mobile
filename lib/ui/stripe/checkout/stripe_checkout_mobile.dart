import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:vendeex_mobile_app/core/contants.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/ui/deals/deals_main_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';

void redirectToCheckout(BuildContext context, String sessionId) async {
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => CheckoutPage(sessionId: sessionId),
  ));
}

class CheckoutPage extends StatefulWidget {
  final String sessionId;

  const CheckoutPage({Key? key, required this.sessionId}) : super(key: key);

  @override
  _CheckoutPageState createState() => _CheckoutPageState(sessionId);
}

class _CheckoutPageState extends WidgetSate<CheckoutPage, DealsMainBloc>
    with SingleTickerProviderStateMixin {
  WebViewController? _webViewController;
  bool isLoading = true;
  final String sessionId;

  _CheckoutPageState(this.sessionId);

  @override
  void initState() {
    super.initState();
    // Enable hybrid composition.
    if (Platform.isAndroid) WebView.platform = SurfaceAndroidWebView();
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: StreamBuilder(
          stream: bloc!.streamController.stream,
          builder: (context, AsyncSnapshot<AppState> snapshot) {
            return ModalProgressHUD(
                color: Colors.white,
                opacity: 0.8,
                progressIndicator: LoadingWidget(),
                child: Container(
                  child: WebView(
                    initialUrl: initialUrl,
                    javascriptMode: JavascriptMode.unrestricted,
                    onWebViewCreated: (webViewController) =>
                    _webViewController = webViewController,
                    onPageFinished: (String url) {

                      if (url == initialUrl) {
                        _redirectToStripe(widget.sessionId);
                      }
                      bloc!.hideLoading();
                      print('url= $url');
                    },
                    onPageStarted: (url) {},
                    navigationDelegate: (NavigationRequest request) {
                      if (request.url
                          .contains('success')) {
                        Navigator.of(context)
                            .pop(); //Navigator.of(context).pushReplacementNamed('/success');
                      } else if (request.url
                          .contains('cancel')) {
                        Navigator.of(context)
                            .pop(); //Navigator.of(context).pushReplacementNamed('/cancel');
                      }
                      return NavigationDecision.navigate;
                    },
                  ),
                  margin: EdgeInsets.only(top: statusBarHeight),
                ),
                inAsyncCall: ((!snapshot.hasData) ||
                    snapshot.hasData && snapshot.data is Loading));
          }),
    );
  }

  String get initialUrl => Constants.urlStripe;

  Future<void> _redirectToStripe(String sessionId) async {
    final redirectToCheckoutJs = '''
var stripe = Stripe(\'${Constants.stripePublishableKey}\');
    
stripe.redirectToCheckout({
  sessionId: '$sessionId'
}).then(function (result) {
  result.error.message = 'Error'
});
''';

    try {
      await _webViewController?.evaluateJavascript(redirectToCheckoutJs);
    } on PlatformException catch (e) {
      if (!e.details.contains(
          'JavaScript execution returned a result of an unsupported type')) {
        rethrow;
      }
    }
  }
}
