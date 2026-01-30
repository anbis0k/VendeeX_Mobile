import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:getwidget/getwidget.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/sign_in.dart';
import 'package:vendeex_mobile_app/domain/model/verify_code.dart';
import 'package:vendeex_mobile_app/ui/auth/RegisterPage.dart';
import 'package:vendeex_mobile_app/ui/auth/SignInPage.dart';
import 'package:vendeex_mobile_app/ui/auth/sign_in_bloc.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class ChangeTypeRegisterPage extends StatefulWidget {
  @override
  _ChangeTypeRegisterState createState() => _ChangeTypeRegisterState();
}

class _ChangeTypeRegisterState
    extends WidgetSate<ChangeTypeRegisterPage, SignInBloc> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  final String assetLogo = 'assets/logo.svg';
  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();
  bool isEnabled = false;
  bool checkBoxValue = false;
  VerifyCode verifyCode = VerifyCode();
  var _codeController = TextEditingController();

  final double minSize = 600;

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
    TextStyle titleStyle = TextStyle(
        color: Color(0xff215274),
        fontSize: ScreenUtil().setSp(12),
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w700);
    TextStyle fieldStyle = TextStyle(
        color: Color(0xff131415),
        fontSize: ScreenUtil().setSp(16),
        fontWeight: FontWeight.w300,
        fontFamily: 'Nunito');
    return Scaffold(
      resizeToAvoidBottomInset: true,
      floatingActionButton: FloatingActionButton(
          child: Icon(Icons.headset_mic),backgroundColor: primary,
          onPressed: () {
            initPlugin();
          }
      ),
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
                                  Image.asset(
                                    "assets/no_photo.png",
                                    width: ScreenUtil().setWidth(90),
                                    height: ScreenUtil().setWidth(90),
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(32),
                                  ),
                                  RichText(
                                    textAlign: TextAlign.center,
                                    text: TextSpan(
                                      text: "Sign Up",
                                      style: TextStyle(
                                          fontSize: ScreenUtil().setSp(32),
                                          color: colorText,
                                          fontWeight: FontWeight.w700,
                                          fontFamily: 'Nunito'),
                                      children: <TextSpan>[
                                        TextSpan(text: '\n'),
                                        TextSpan(
                                            text: "Create VendeeX Account",
                                            style: TextStyle(
                                                fontSize:
                                                    ScreenUtil().setSp(14),
                                                color: Color(0xff6C757D),
                                                fontWeight: FontWeight.w400,
                                                fontFamily: 'Nunito'))
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        top: ScreenUtil().setHeight(24),
                                        left: ScreenUtil().setWidth(16),
                                        right: ScreenUtil().setWidth(16),
                                        bottom: ScreenUtil().setHeight(24)),
                                    child: FormBuilder(
                                        key: _fbKey,
                                        autovalidateMode:
                                            AutovalidateMode.onUserInteraction,

                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            SizedBox(
                                              height: ScreenUtil().setHeight(8),
                                            ),
                                            Text(
                                              'Select type of Registration:',
                                              style: titleStyle,
                                            ),
                                            SizedBox(
                                              height: ScreenUtil().setHeight(4),
                                            ),

                                            FormBuilderRadioGroup(
                                                decoration:
                                                    _getInputDecoration(''),
                                                activeColor: primary,
                                                controlAffinity:
                                                    ControlAffinity.leading,
                                                 orientation: OptionsOrientation.vertical,
                                                name: 'type',
                                                initialValue: 0,
                                              validator: FormBuilderValidators.compose([
                                                  FormBuilderValidators
                                                      .required(context)
                                                ]),
                                                options: [
                                                  FormBuilderFieldOption(
                                                    value: 0,
                                                    child: Text(
                                                      'Personal',
                                                      style: fieldStyle,
                                                    ),
                                                  ),
                                                  FormBuilderFieldOption(
                                                    value: 1,
                                                    child: Text(
                                                      'Business',
                                                      style: fieldStyle,
                                                    ),
                                                  ),
                                                  FormBuilderFieldOption(
                                                    value: 2,
                                                    child: Text(
                                                      'Charity',
                                                      style: fieldStyle,
                                                    ),
                                                  )
                                                ]),
                                          ],
                                        )),
                                  ),
                                  Expanded(
                                    child: Container(),
                                  ),
                                  Container(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: <Widget>[
                                        GFButton(
                                          onPressed: () {
                                            int type = _fbKey.currentState!.fields["type"]!.value;
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                      ThemeConsumer(
                                                          child:
                                                              RegisterPage(type: type,))),
                                            );
                                          },
                                          fullWidthButton: true,
                                          child: Text("Create",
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
                                            height: ScreenUtil().setWidth(8)),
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
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                  "Already have an account? Log In",
                                                  style: TextStyle(
                                                      fontSize: ScreenUtil()
                                                          .setSp(12),
                                                      color: Color(0xff215274),
                                                      fontFamily: 'Nunito',
                                                      fontWeight:
                                                          FontWeight.w400)),
                                              Icon(
                                                Icons.arrow_forward,
                                                size: 16,
                                                color: Color(0xff215274),
                                              )
                                            ],
                                          ),
                                          shape: GFButtonShape.standard,
                                          size: ScreenUtil().setWidth(48),
                                          type: GFButtonType.outline,
                                          color: Colors.white,
                                          borderSide: BorderSide(
                                              color: Color(0x00e8eef4),
                                              width: ScreenUtil().setWidth(2)),
                                        ),
                                        SizedBox(
                                            height: ScreenUtil().setWidth(74)),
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

  InputDecoration _getInputDecoration(String hintText, {int padding = 0}) {
    return new InputDecoration(
      border: OutlineInputBorder(),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
            color: Color(0xffBFCFCE), width: ScreenUtil().setWidth(1)),
        borderRadius: BorderRadius.circular(ScreenUtil().setWidth(2)),
      ),
      contentPadding: EdgeInsets.only(
        right: ScreenUtil().setWidth(16.0),
        top: ScreenUtil().setWidth(8),
        bottom: ScreenUtil().setWidth(8),
        left: ScreenUtil().setWidth(16.0),
      ),
      fillColor: Colors.white,
      counterStyle: TextStyle(
          fontSize: ScreenUtil().setSp(12),
          color: Color(0xffBFCFCE),
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w300),
      hintText: hintText,
      labelStyle: TextStyle(
          fontSize: ScreenUtil().setSp(16),
          color: Color(0xffBFCFCE),
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w300),
      hintStyle: TextStyle(
          fontSize: ScreenUtil().setSp(16),
          color: Color(0xffBFCFCE),
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w300),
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
