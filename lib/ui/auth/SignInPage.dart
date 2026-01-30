import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:getwidget/components/button/gf_button.dart';
import 'package:getwidget/getwidget.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/sign_in.dart';
import 'package:vendeex_mobile_app/domain/model/verify_code.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/ui/auth/ConfirmCodePage.dart';
import 'package:vendeex_mobile_app/ui/auth/RegisterPage.dart';
import 'package:vendeex_mobile_app/ui/auth/sign_in_bloc.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class SignInPage extends StatefulWidget {
  @override
  _SignInState createState() => _SignInState();
}

class _SignInState extends WidgetSate<SignInPage, SignInBloc> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();

  bool _canCheckBiometrics = false;
  final String assetLogo = 'assets/logo.svg';
  bool isEnabled = false;
  bool _obscureText = true;
  bool isRouteCommunity = false;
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
        goToConfirmCode(verifyCode);

        //showDialogCode();
      }else
      if (data is RequestVerify) {
        goToHome(context, page: isRouteCommunity ? 3 : 0);
      }else if (data is RequestIn) {
        goToHome(context, page: isRouteCommunity ? 3 : 0);
      }
    });

    super.initState();
  }

  goToConfirmCode(VerifyCode verifyCode) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: ConfirmCodePage(
                verifyCode: verifyCode,
                isRouteCommunity: isRouteCommunity,
              ))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
          child: Icon(Icons.headset_mic),backgroundColor: primary,
          onPressed: () {
            initPlugin();
          }
      ),
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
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
                child: LayoutBuilder(builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                          minWidth: constraints.maxWidth,
                          minHeight: constraints.maxHeight),
                      child: IntrinsicHeight(
                        child: Container(
                          padding: EdgeInsets.only(
                              top: (MediaQuery.of(context).padding.top)),
                          decoration: BoxDecoration(color: Color(0xffffffff)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Padding(
                                padding: EdgeInsets.only(
                                    left: ScreenUtil().setWidth(16),
                                    top: ScreenUtil().setHeight(23),
                                    right: ScreenUtil().setWidth(16)),
                                child: Text(
                                  "Log In",
                                  style: TextStyle(
                                      color: colorText,
                                      fontSize: ScreenUtil().setSp(34),
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Container(),
                              ),
                              SizedBox(
                                height: ScreenUtil().setHeight(24),
                              ),
                              Container(
                                  padding: EdgeInsets.only(
                                      left: ScreenUtil().setWidth(16),
                                      right: ScreenUtil().setWidth(16),
                                      top: ScreenUtil().setHeight(4)),
                                  child: FormBuilder(
                                    key: _fbKey,
                                    autovalidateMode: AutovalidateMode.disabled,
                                    onChanged: () {
                                      if (_fbKey.currentState!
                                          .saveAndValidate()) {
                                        enableButton();
                                      } else {
                                        disableButton();
                                      }
                                    },
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          "Email or Username",
                                          style: TextStyle(
                                              color: Color(0xff215274),
                                              fontSize: ScreenUtil().setSp(14),
                                              fontWeight: FontWeight.w700),
                                        ),
                                        SizedBox(
                                          height: ScreenUtil().setHeight(4),
                                        ),
                                        FormBuilderTextField(
                                          name: "email",
                                          textCapitalization:
                                          TextCapitalization.none,
                                          keyboardType: TextInputType.text,
                                          style: TextStyle(
                                              color: phoneCodeColor,
                                              fontSize: ScreenUtil().setSp(16)),
                                          inputFormatters: [
                                            LengthLimitingTextInputFormatter(
                                                128),
                                          ],
                                          decoration:
                                              _getInputDecorationLogin(),
                                          validator: FormBuilderValidators.compose([
                                            FormBuilderValidators.required(context,
                                                errorText: S
                                                    .of(context)
                                                    .fieldCannotBeEmpty)
                                          ]),
                                        ),
                                        SizedBox(
                                            height: ScreenUtil().setHeight(24)),
                                        Text(
                                          S.of(context).password,
                                          style: TextStyle(
                                              color: Color(0xff215274),
                                              fontSize: ScreenUtil().setSp(14),
                                              fontWeight: FontWeight.w700),
                                        ),
                                        SizedBox(
                                          height: ScreenUtil().setHeight(4),
                                        ),
                                        FormBuilderTextField(
                                          name: "password",
                                          obscureText: _obscureText,

                                          style: textRegisterStyle,
                                          decoration:
                                              _getInputDecorationPassword(),
                                          inputFormatters: [
                                            LengthLimitingTextInputFormatter(
                                                20),
                                          ],
                                          validator: FormBuilderValidators.compose([
                                            FormBuilderValidators.required(context,
                                                errorText: S
                                                    .of(context)
                                                    .fieldCannotBeEmpty),
                                          ]),
                                        ),
                                      ],
                                    ),
                                  )),
                              SizedBox(height: ScreenUtil().setWidth(8)),
                              Container(
                                child: Row(
                                  children: [
                                    GFCheckbox(
                                      size: ScreenUtil().setWidth(22),
                                      activeBgColor: primary,
                                      onChanged: (value) {
                                        setState(() {
                                          isRouteCommunity = value;
                                        });
                                      },
                                      value: isRouteCommunity,
                                    ),
                                    SizedBox(
                                      width: ScreenUtil().setWidth(4),
                                    ),
                                    Text('Take me to my communities page',
                                        style: TextStyle(
                                            color: Color(0xff131415),
                                            fontWeight: FontWeight.w300,
                                            fontSize: ScreenUtil().setSp(14)))
                                  ],
                                ),
                                margin: EdgeInsets.only(
                                    left: ScreenUtil().setWidth(16),
                                    right: ScreenUtil().setWidth(16)),
                              ),
                              SizedBox(height: ScreenUtil().setWidth(16)),
                              GestureDetector(
                                onTap: () {
                                  goResetPassword(context);
                                },
                                child: Container(
                                  padding: EdgeInsets.only(
                                      right: ScreenUtil().setWidth(16)),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Forgot your password?',
                                        style: TextStyle(
                                            color: Color(0xff215274),
                                            fontWeight: FontWeight.w900,
                                            fontSize: ScreenUtil().setSp(14)),
                                      ),
                                    ],
                                  ),
                                  height: ScreenUtil().setHeight(48),
                                ),
                              ),
                              Column(
                                children: <Widget>[
                                  Container(
                                    child: GFButton(
                                      onPressed: isEnabled
                                          ? () => loginFunction(
                                              _fbKey.currentState!.value)
                                          : null,
                                      fullWidthButton: true,
                                      child: Text('Log In',
                                          style: TextStyle(
                                              fontSize: ScreenUtil().setSp(17),
                                              color: Colors.white,
                                              fontWeight: FontWeight.w900)),
                                      type: GFButtonType.solid,
                                      size: ScreenUtil().setHeight(48),
                                      color: Color(0xff2BB473),
                                    ),
                                    margin: EdgeInsets.all(
                                        ScreenUtil().setWidth(16)),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.of(context).pushReplacement(
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  ThemeConsumer(
                                                      child: RegisterPage(type: 0,))));
                                    },
                                    child: Container(
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Not a member? Join ',
                                            style: TextStyle(
                                                color: Color(0xff215274),
                                                fontWeight: FontWeight.w900,
                                                fontSize:
                                                    ScreenUtil().setSp(14)),
                                          ),
                                          Icon(
                                            Icons.arrow_forward,
                                            color: Color(0xff215274),
                                          )
                                        ],
                                      ),
                                      height: ScreenUtil().setHeight(48),
                                    ),
                                  ),
                                ],
                              ),
                              Expanded(
                                child: Container(),
                                flex: 2,
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                inAsyncCall: (snapshot.hasData && snapshot.data is Loading));
          }),
    );
  }

  InputDecoration _getInputDecorationPassword() {
    return InputDecoration(
      border: OutlineInputBorder(),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
            color: Color(0xffBFCFCE), width: ScreenUtil().setWidth(1)),
        borderRadius: BorderRadius.circular(ScreenUtil().setWidth(2)),
      ),
      contentPadding: EdgeInsets.only(
        right: ScreenUtil().setWidth(16.0),
        left: ScreenUtil().setWidth(16.0),
      ),
      fillColor: Colors.white,
      counterText: "",
      hintStyle: TextStyle(fontSize: 16.0, color: Color(0xffBFCFCE)),
      hintText: '*************',
      suffixIcon: Padding(
          padding: EdgeInsets.only(
            left: ScreenUtil().setWidth(16.0),
          ),
          child: IconButton(
            color: _obscureText ? Color(0xff454545) : Color(0xff215274),
            icon: Icon(Icons.remove_red_eye),
            onPressed: () {
              setState(() {
                _obscureText = !_obscureText;
              });
            },
          )),
    );
  }

  InputDecoration _getInputDecorationLogin() {
    return InputDecoration(
        border: OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
              color: Color(0xffBFCFCE), width: ScreenUtil().setWidth(1)),
          borderRadius: BorderRadius.circular(ScreenUtil().setWidth(2)),
        ),
        contentPadding: EdgeInsets.only(
          right: ScreenUtil().setWidth(16.0),
          left: ScreenUtil().setWidth(16.0),
        ),
        fillColor: Colors.white,
        counterText: "",
        hintStyle: TextStyle(fontSize: 16.0, color: Color(0xffBFCFCE)),

        hintText: "email@example.com");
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
