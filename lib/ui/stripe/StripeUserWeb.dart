import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:vendeex_mobile_app/core/contants.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/ui/deals/deals_main_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';



class StripeUserWebPage extends StatefulWidget {
  final String url;

  const StripeUserWebPage({Key? key, required this.url}) : super(key: key);

  @override
  _StripeUserWebState createState() => _StripeUserWebState(url);
}

class _StripeUserWebState
    extends WidgetSate<StripeUserWebPage, DealsMainBloc>
    with SingleTickerProviderStateMixin {

  bool isLoading = true;
  String url;

  _StripeUserWebState(this.url);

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
      appBar: AppBar(
        elevation: 3.0,
        title: SvgPicture.asset(
          "assets/logo_VendeeX.svg",
          height: ScreenUtil().setWidth(32),
          fit: BoxFit.fitHeight,
        ),
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: btnBack),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder(
          stream: bloc!.streamController.stream,
          builder: (context, AsyncSnapshot<AppState> snapshot) {
            return ModalProgressHUD(
                color: Colors.white,
                opacity: 0.8,
                progressIndicator: LoadingWidget(),
                child: Container(
                  child: WebView(
                    initialUrl: url,
                    javascriptMode: JavascriptMode.unrestricted,

                    onPageFinished: (String url) {
                      bloc!.hideLoading();
                      print('url= $url');
                    },
                    onPageStarted: (url) {
                      if (url.contains(Constants.urlServer)){
                        bloc!.loading();
                      }
                      print('url= $url');
                    },
                    navigationDelegate: (NavigationRequest request) {
                      if (request.url.contains(Constants.urlServer)) {
                        Navigator.of(context).pop({'isUpdate': true}); //Navigator.of(context).pushReplacementNamed('/success');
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

}
