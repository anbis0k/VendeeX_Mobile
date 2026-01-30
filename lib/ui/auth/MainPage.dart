import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getwidget/getwidget.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/sign_in.dart';
import 'package:vendeex_mobile_app/domain/model/verify_code.dart';
import 'package:vendeex_mobile_app/ui/auth/SignInPage.dart';
import 'package:vendeex_mobile_app/ui/auth/ChangeTypeRegiserPage.dart';
import 'package:vendeex_mobile_app/ui/auth/sign_in_bloc.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class MainAuthPage extends StatefulWidget {
  @override
  _MainState createState() => _MainState();
}

class _MainState extends WidgetSate<MainAuthPage, SignInBloc> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  final String assetLogo = 'assets/logo.svg';
  bool isEnabled = false;
  bool checkBoxValue = false;
  VerifyCode verifyCode = VerifyCode();
  var _codeController = TextEditingController();
  List<String> images = [
    'assets/main_mobile_illustration.svg',
    'assets/image_2.svg',
    'assets/image_3.svg'
  ];
  List<String> textImage = [
    'Sharing Economy',
    'Supporting Communities',
    'Empowering Buyers'
  ];
  final double minSize = 600;
  num? indexGFCarousel;

  enableButton() {
    setState(() {
      isEnabled = true;
    });
  }

  disableButton() {
    setState(() {
      isEnabled = false;
    });
  }

  verifyFunction(String code) {
    verifyCode.code = code;
    bloc!.verifyCode(verifyCode);
  }

  @override
  void dispose() {
    super.dispose();
  }

  loginFunction(Map<String, dynamic> json) {
    print("Value - $json");
    SignIn signIn = SignIn.fromJson(json);
    bloc!.signIn(signIn);
  }

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) showError(data.message??"");
      if (data is RequestLogin) {
        verifyCode.token = data.token;
        showDialogCode();
      }
      if (data is RequestVerify) {
        goToHome(
          context,
        );
      }
    });

    super.initState();
  }

  void showDialogCode() {
    AwesomeDialog(
      context: context,
      animType: AnimType.SCALE,
      dialogType: DialogType.INFO,
      btnOkText: "Ok",
      btnCancelText: "No Thanks",
      dismissOnBackKeyPress: false,
      dismissOnTouchOutside: false,
      btnOkOnPress: () {
        verifyFunction(_codeController.text);
        _codeController.clear();
      },
      btnCancelOnPress: () {},
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Verify Code:',
              textAlign: TextAlign.start,
              style: Theme.of(context).textTheme.headline6,
            ),
            SizedBox(
              height: 10,
            ),
            Material(
              elevation: 0,
              color: Colors.blueGrey.withAlpha(40),
              child: TextFormField(
                autofocus: true,
                minLines: 1,
                controller: _codeController,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(ScreenUtil().setWidth(8)),
                  labelText: 'Code',
                ),
              ),
            ),
            SizedBox(
              height: 10,
            ),
          ],
        ),
      ),
    )..show();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        elevation: 0.0,
        title:
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: "Welcome to",
            style: TextStyle(
                fontSize: ScreenUtil().setSp(14),
                color: colorText,
                fontWeight: FontWeight.w700,
                fontFamily: 'Nunito'),
            children: <TextSpan>[
              TextSpan(text: '\n'),
              TextSpan(
                  text: "My VendeeX",
                  style: TextStyle(
                      fontSize:
                      ScreenUtil().setSp(24),
                      color: colorText,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Nunito'))
            ],
          ),
        ),
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: btnBack),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
          child: Icon(Icons.headset_mic),
          backgroundColor: primary,
          onPressed: () {
            initPlugin();
          }),
      key: _scaffoldKey,
      body: StreamBuilder(
          stream: bloc!.streamController.stream,
          builder: (context, AsyncSnapshot<AppState> snapshot) {
            return ModalProgressHUD(
                color: Colors.white,
                opacity: 0.8,
                progressIndicator: LoadingWidget(),
                child: Stack(
                  fit: StackFit.passthrough,
                  children: <Widget>[
                    LayoutBuilder(builder: (context, constraints) {
                      return SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                              minWidth: constraints.maxWidth,
                              minHeight: constraints.maxHeight),
                          child: IntrinsicHeight(
                            child: Container(
                              padding: EdgeInsets.only(
                                  top: (MediaQuery.of(context).padding.top)),
                              decoration:
                                  BoxDecoration(color: Color(0xffffffff)),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[

                                  Expanded(
                                    child: Container(),
                                  ),
                                  GFCarousel(
                                    activeIndicator: Color(0xff215274),
                                    enableInfiniteScroll: images.length > 0,
                                    initialPage: images.length > 1 ? 2 : 0,
                                    //pagination: true,
                                    autoPlay: true,
                                    viewportFraction: 0.8,
                                    height: ScreenUtil().setWidth(275),
                                    aspectRatio: 1.4,
                                    enlargeMainPage: true,
                                    pagerSize: ScreenUtil().setWidth(8),
                                    items: images.map(
                                      (image) {
                                        return Container(
                                          padding: EdgeInsets.all(
                                              ScreenUtil().setHeight(24)),
                                          margin: EdgeInsets.only(
                                              right: ScreenUtil().setWidth(5),
                                              left: ScreenUtil().setWidth(5),
                                              top: ScreenUtil().setWidth(5),
                                              bottom:
                                                  ScreenUtil().setWidth(34)),
                                          child: SvgPicture.asset(
                                            image.isNotEmpty
                                                ? image
                                                : "assets/no_photo.png",
                                            width: ScreenUtil().setWidth(317),
                                            height: ScreenUtil().setWidth(227),
                                            fit: BoxFit.contain,
                                            alignment: Alignment.center,
                                            //cancelToken: cancellationToken,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.all(
                                                Radius.circular(
                                                    ScreenUtil().setWidth(6))),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Color(0xffececec),
                                                offset: Offset(0, 2),
                                                blurRadius: 12,
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ).toList(),
                                    onPageChanged: (index) {
                                      setState(() {
                                        indexGFCarousel = index;
                                      });
                                    },
                                  ),
                                  Text(
                                      indexGFCarousel != null
                                          ? textImage[indexGFCarousel! as int]
                                          : textImage[0],
                                      style: TextStyle(
                                          fontSize: ScreenUtil().setSp(16),
                                          color: colorText,
                                          fontWeight: FontWeight.w700,
                                          fontFamily: 'Nunito')),
                                  Expanded(
                                    flex: 4,
                                    child: Container(
                                      height: ScreenUtil().setHeight(70),
                                    ),
                                  ),
                                  Container(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: <Widget>[
                                        GFButton(
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                      ThemeConsumer(
                                                          child: SignInPage())),
                                            );
                                          },
                                          fullWidthButton: true,
                                          child: Text("Log In",
                                              style: TextStyle(
                                                  fontSize:
                                                      ScreenUtil().setSp(17),
                                                  color: Colors.black,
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
                                        SizedBox(
                                            height: ScreenUtil().setWidth(8)),
                                        GFButton(
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                      ThemeConsumer(
                                                          child:
                                                              ChangeTypeRegisterPage())),
                                            );
                                          },
                                          fullWidthButton: true,
                                          child: Text("Sign Up",
                                              style: TextStyle(
                                                  fontSize:
                                                      ScreenUtil().setSp(17),
                                                  color: Colors.white,
                                                  fontFamily: 'Nunito',
                                                  fontWeight: FontWeight.w700)),
                                          shape: GFButtonShape.standard,
                                          size: ScreenUtil().setWidth(48),
                                          type: GFButtonType.solid,
                                          color: Color(0xff2bb473),
                                        ),
                                        SizedBox(
                                            height: ScreenUtil().setWidth(24)),
                                      ],
                                    ),
                                    margin: EdgeInsets.all(
                                        ScreenUtil().setWidth(16)),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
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
          fontSize: 16,
        ),
        textAlign: TextAlign.center,
      ),
    ));
  }
}
