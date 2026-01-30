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
import 'package:vendeex_mobile_app/domain/model/edit_profile_data.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/ui/auth/sign_in_bloc.dart';
import 'package:vendeex_mobile_app/ui/profile/ChangeForgotPasswordPage.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class ForgotPasswordPage extends StatefulWidget {
  @override
  _ForgotPasswordState createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends WidgetSate<ForgotPasswordPage, SignInBloc> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();

  bool _canCheckBiometrics = false;
  final String assetLogo = 'assets/logo.svg';
  bool isEnabled = false;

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

  @override
  void dispose() {
    super.dispose();
  }

  forgotPasswordFunction(Map<String, dynamic> json) {
    print("Value - $json");
    var email = json['email'].toString();
    bloc!.forgotPassword(email);
  }

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) showError(data.message??"");
      if (data is ResetPasswordSuccess) {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => ThemeConsumer(
                  child: ChangeForgotPasswordPage(changePassword: ChangePassword(token: data.tfa_token,)))),
        );
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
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
                          margin: EdgeInsets.only(
                              top: (MediaQuery.of(context).padding.top)),
                          decoration: BoxDecoration(color: Color(0xffffffff)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Padding(
                                padding: EdgeInsets.only(
                                    left: ScreenUtil().setWidth(16),
                                    top: ScreenUtil().setHeight(16),bottom: ScreenUtil().setHeight(16),
                                    right: ScreenUtil().setWidth(16)),
                                child: Text(
                                  "Forgot your password?",
                                  style: TextStyle(
                                      color: colorText,
                                      fontSize: ScreenUtil().setSp(34),
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(
                                    left: ScreenUtil().setWidth(16),
                                    right: ScreenUtil().setWidth(16)),
                                child:  Text(
                                  "Enter your e-mail address and we’ll send you a link to reset your password.",
                                  style: TextStyle(
                                      color: Color(0xff6C757D),
                                      fontSize: ScreenUtil().setSp(14)),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Container(),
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
                                          "Email",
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
                                          maxLines: 1,
                                          autofocus: true,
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
                                                    .fieldCannotBeEmpty),
                                            FormBuilderValidators.email(context)
                                          ]),
                                        ),

                                      ],
                                    ),
                                  )),

                              SizedBox(height: ScreenUtil().setWidth(16)),

                              Column(
                                children: <Widget>[
                                  Container(
                                    child: GFButton(
                                      onPressed: isEnabled
                                          ? () => forgotPasswordFunction(
                                              _fbKey.currentState!.value)
                                          : null,
                                      fullWidthButton: true,
                                      child: Text('Reset',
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
        labelText: '',
        hintText: S.of(context).email);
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
