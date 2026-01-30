import 'dart:collection';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getwidget/components/button/gf_button.dart';
import 'package:getwidget/getwidget.dart';

import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/contants.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/ui/auth/register_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';
import 'package:webview_flutter/webview_flutter.dart';

class LegalStaffPage extends StatefulWidget {
  @override
  _LegalStaffState createState() => _LegalStaffState();
}

class _LegalStaffState extends WidgetSate<LegalStaffPage, RegisterBloc> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  bool isEnabled = false;
  final String assetLogo = 'assets/logo.svg';
  WebViewController? _webViewController;
  HashMap<String, dynamic> countries = HashMap();

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) showError(data.message??'');
    });
    super.initState();
    if (Platform.isAndroid) WebView.platform = SurfaceAndroidWebView();
  }

  registerFunction() {
    Navigator.of(context).pop({'isAccept': true});
  }

  Future<void> _hideHeader() async {
    try {
      await _webViewController?.evaluateJavascript(
          "document.querySelector('.app__header').style.display = 'none';");
      await _webViewController?.evaluateJavascript(
          "document.querySelector('.app__footer').style.display = 'none';");
    } on PlatformException catch (e) {
      if (!e.details.contains(
          'JavaScript execution returned a result of an unsupported type')) {
        rethrow;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 1.0,
        title: SvgPicture.asset(
          "assets/logo_VendeeX.svg",
          height: ScreenUtil().setWidth(32),
          fit: BoxFit.fitHeight,
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: btnBack),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder(
          stream: bloc!.streamController.stream,
          builder: (context, AsyncSnapshot<AppState> snapshot) {
            return ModalProgressHUD(
                color: Colors.white,
                opacity: 0.8,
                progressIndicator: LoadingWidget(),
                child: Stack(
                  children: [
                    Container(
                      child: WebView(
                        initialUrl: "${Constants.server_url}/legal-stuff",
                        javascriptMode: JavascriptMode.unrestricted,
                        onWebViewCreated: (webViewController) =>
                            _webViewController = webViewController,
                        onPageFinished: (String url) {
                          print('url= $url');
                          _hideHeader();
                          bloc!.hideLoading();
                        },
                        onPageStarted: (url) {
                          if (url.contains(Constants.urlServer)) {
                            bloc!.loading();
                          }
                          print('url= $url');
                        },
                        navigationDelegate: (NavigationRequest request) {
                          if (request.url.contains(Constants.urlServer)) {
                            // Navigator.of(context).pop({'isUpdate': true}); //Navigator.of(context).pushReplacementNamed('/success');
                          }
                          return NavigationDecision.navigate;
                        },
                      ),
                      margin:
                          EdgeInsets.only(bottom: ScreenUtil().setWidth(136)),
                    ),
                    Positioned(
                        child: Column(
                      children: [
                        SizedBox(height: ScreenUtil().setWidth(32)),
                        Padding(
                          padding: EdgeInsets.only(
                              top: ScreenUtil().setHeight(0),
                              left: ScreenUtil().setWidth(16),
                              right: ScreenUtil().setWidth(16),
                              bottom: ScreenUtil().setHeight(0)),
                          child: GFButton(
                            fullWidthButton: true,
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text("Go Back",
                                style: TextStyle(
                                    fontSize: ScreenUtil().setSp(17),
                                    color: Color(0xff131415),
                                    fontFamily: 'Nunito',
                                    fontWeight: FontWeight.w700)),
                            shape: GFButtonShape.standard,
                            size: ScreenUtil().setWidth(48),
                            type: GFButtonType.outline,
                            color: Colors.white,
                            borderSide: BorderSide(
                                color: Color(0xffe8eef4),
                                width: ScreenUtil().setWidth(2)),
                          ),
                        ),
                        SizedBox(height: ScreenUtil().setWidth(8)),
                        Padding(
                          padding: EdgeInsets.only(
                              top: ScreenUtil().setHeight(0),
                              left: ScreenUtil().setWidth(16),
                              right: ScreenUtil().setWidth(16),
                              bottom: ScreenUtil().setHeight(0)),
                          child: GFButton(
                            fullWidthButton: true,
                            onPressed: () => registerFunction(),
                            child: Text('Accept, Register Me',
                                style: TextStyle(
                                    fontSize: ScreenUtil().setSp(17),
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700)),
                            type: GFButtonType.solid,
                            size: ScreenUtil().setHeight(48),
                            color: Color(0xff2BB473),
                          ),
                        ),
                        SizedBox(height: ScreenUtil().setWidth(16)),
                      ],
                    ),bottom: 0.0,left: 0.0,right: 0.0,)
                  ],
                ),
                inAsyncCall: (snapshot.hasData && snapshot.data is Loading));
          }),
    );
  }

  void showError(String? message) {
    _scaffoldKey.currentState!.showSnackBar(SnackBar(
      content: Text(
        message!=null?message:"",
        style: TextStyle(
          fontSize: 20,
        ),
        textAlign: TextAlign.center,
      ),
    ));
  }
}
