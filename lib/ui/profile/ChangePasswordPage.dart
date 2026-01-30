import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:getwidget/getwidget.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/edit_profile_data.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/ui/auth/ConfirmCodePage.dart';
import 'package:vendeex_mobile_app/ui/profile/change_password_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class ChangePasswordPage extends StatefulWidget {
  @override
  _ChangePasswordState createState() => _ChangePasswordState();
}

class _ChangePasswordState
    extends WidgetSate<ChangePasswordPage, ChangePasswordBloc> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();
  final String assetBack = 'assets/ic_back.svg';
  final String icon = 'assets/ic_dialog_registration.svg';
  bool isEnabled = false;
  var changePassword = ChangeMyPassword();
  var _codeController = TextEditingController();
  String _password = '';

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) showError(data.message??"");
      if (data is RequestPhoneVerify) {}
      if (data is Success) {
        Navigator.of(context).pop({'passwordChange': true});
      }
    });
    super.initState();
  }

  goToConfirmCode(ChangePassword changePassword) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: ConfirmCodePage(
                typeConfirm: TypeConfirm.ChangePassword,
                changePassword: changePassword,
              ))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        Navigator.of(context).pop({'passwordChange': true});
      }
    }
  }

  verifyFunction() {
    bloc!.changeMyPassword(changePassword);
  }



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

  goBack(BuildContext context) {
    Navigator.pop(context);
  }

  nextFunction(Map<String, dynamic> json) {
    changePassword.newPassword =
        _fbKey.currentState!.fields['newPassword']!.value;
    changePassword.confirmNewPassword =
        _fbKey.currentState!.fields['confirmNewPassword']!.value;
    changePassword.oldPassword =
        _fbKey.currentState!.fields['oldPassword']!.value;
    bloc!.changeMyPassword(changePassword);
  }

  // Initially password is obscure
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    TextStyle titleStyle = TextStyle(
        color: Color(0xff215274),
        fontSize: ScreenUtil().setSp(14),
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w700);
    TextStyle fieldStyle = TextStyle(
        color: phoneCodeColor,
        fontSize: ScreenUtil().setSp(16),
        fontFamily: 'Nunito');
    return Scaffold(
      resizeToAvoidBottomInset: true,
      key: _scaffoldKey,
      appBar: AppBar(
        elevation: 3.0,
        title: Text(
          S.of(context).changePassword,
          style: TextStyle(
              color: Color(0xff131415),
              fontSize: ScreenUtil().setSp(20),
              fontWeight: FontWeight.w700),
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
                child: Stack(
                  fit: StackFit.passthrough,
                  children: <Widget>[
                    Container(
                      width: MediaQuery.of(context).size.width,
                      height: MediaQuery.of(context).size.height,
                      decoration: BoxDecoration(
                        color: Color(0xffFAFCFC),
                      ),
                    ),
                    SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Padding(
                            padding: EdgeInsets.only(
                                left: ScreenUtil().setWidth(24),
                                right: ScreenUtil().setWidth(24),
                                top: ScreenUtil().setHeight(23)),
                            child: FormBuilder(
                              key: _fbKey,
                              autovalidateMode: AutovalidateMode.disabled,
                              onChanged: () {
                                if (_fbKey.currentState!.saveAndValidate()) {
                                  enableButton();
                                } else {
                                  disableButton();
                                }
                              },
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'What would you like your new password to be?',
                                    style: TextStyle(
                                        color: Color(0xff6C757D),
                                        fontSize: ScreenUtil().setSp(14)),
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(35),
                                  ),
                                  Text(
                                    'Current Password',
                                    style: titleStyle,
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(4),
                                  ),
                                  FormBuilderTextField(
                                    name: "oldPassword",
                                    obscureText: _obscureText,
                                    maxLines: 1,
                                    autofocus: true,
                                    style: fieldStyle,
                                    decoration: _getInputDecorationPassword(
                                        'Current Password'),
                                    inputFormatters: [
                                      LengthLimitingTextInputFormatter(20),
                                    ],
                                      validator: FormBuilderValidators.compose([
                                      FormBuilderValidators.required(context,
                                          errorText:
                                              S.of(context).fieldCannotBeEmpty),
                                    ]),
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(24),
                                  ),
                                  Text(
                                    'New Password',
                                    style: titleStyle,
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(4),
                                  ),
                                  FormBuilderTextField(
                                    name: "newPassword",
                                    obscureText: _obscureText,
                                    maxLines: 1,
                                    autofocus: true,
                                    style: fieldStyle,
                                    decoration: _getInputDecorationPassword(
                                        'New Password'),
                                    inputFormatters: [
                                      LengthLimitingTextInputFormatter(20),
                                    ],
                                    onChanged: (value) {
                                      setState(() {
                                        _password = value.toString();
                                      });
                                    },
                                      validator: FormBuilderValidators.compose([
                                      FormBuilderValidators.required(context,
                                          errorText:
                                              S.of(context).fieldCannotBeEmpty),
                                      FormBuilderValidators.match(context,
                                          r"^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)[a-zA-Z\d]{8,}$")
                                    ]),
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(24),
                                  ),
                                  Text(
                                    "Confirm Password",
                                    style: titleStyle,
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(4),
                                  ),
                                  FormBuilderTextField(
                                    name: "confirmNewPassword",
                                    obscureText: _obscureText,
                                    maxLines: 1,
                                    style: fieldStyle,
                                    decoration: _getInputDecorationPassword(
                                        'Confirm Password'),
                                    inputFormatters: [
                                      LengthLimitingTextInputFormatter(20),
                                    ],
                                      validator: FormBuilderValidators.compose([
                                      FormBuilderValidators.required(context,
                                          errorText:
                                              S.of(context).fieldCannotBeEmpty),
                                      (val) {
                                        if (_fbKey
                                                    .currentState!
                                                    .fields['newPassword']!
                                                    .value !=
                                                val &&
                                            (val != null || val!.isNotEmpty)) {
                                          return S.of(context).passwordMismatch;
                                        }
                                        return null;
                                      }
                                    ]),
                                  ),
                                  SizedBox(height: ScreenUtil().setWidth(14)),
                                  Text(
                                    'Passwords must:',
                                    style: titleStyle,
                                  ),
                                  SizedBox(
                                    height: ScreenUtil().setHeight(4),
                                  ),
                                  ...rulesPassword(),
                                  Container(
                                    width: MediaQuery.of(context).size.width,
                                    margin: EdgeInsets.only(
                                        top: ScreenUtil().setHeight(32)),
                                    padding: EdgeInsets.only(
                                        right: ScreenUtil().setWidth(15),
                                        bottom: ScreenUtil().setHeight(32),
                                        left: ScreenUtil().setWidth(15)),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        GFButton(
                                          onPressed: isEnabled
                                              ? () => nextFunction(
                                                  _fbKey.currentState!.value)
                                              : null,
                                          fullWidthButton: true,
                                          padding: EdgeInsets.only(
                                            right: ScreenUtil().setWidth(40),
                                            left: ScreenUtil().setWidth(40),
                                          ),
                                          child: Text(S.of(context).change,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                              )),
                                          shape: GFButtonShape.standard,
                                          color: Color(0xFF2BB473),
                                          size: ScreenUtil().setWidth(50),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                inAsyncCall: (snapshot.hasData && snapshot.data is Loading));
          }),
    );
  }

  List<Widget> rulesPassword() {
    List<Widget> rules = [];
    rules.add(
      Row(
        children: [
          (RegExp(r".{8,}").hasMatch(_password))
              ? Icon(
                  Icons.check,
                  size: ScreenUtil().setWidth(16),
                  color: Color(0xff215274),
                )
              : Icon(
                  Icons.remove,
                  size: ScreenUtil().setWidth(16),
                  color: Color(0xff2A6E91),
                ),
          SizedBox(
            width: ScreenUtil().setWidth(4),
          ),
          Text('Be a minimum of 8 characters',
              style: TextStyle(
                  fontSize: ScreenUtil().setSp(12), color: Color(0xff2A6E91)))
        ],
      ),
    );
    rules.add(
      Row(
        children: [
          (RegExp(r'(?=.*?[a-z])').hasMatch(_password))
              ? Icon(
                  Icons.check,
                  size: ScreenUtil().setWidth(16),
                  color: Color(0xff215274),
                )
              : Icon(
                  Icons.remove,
                  size: ScreenUtil().setWidth(16),
                  color: Color(0xff2A6E91),
                ),
          SizedBox(
            width: ScreenUtil().setWidth(4),
          ),
          Text('Include at least one lowercase letter (a-z)',
              style: TextStyle(
                  fontSize: ScreenUtil().setSp(12), color: Color(0xff2A6E91)))
        ],
      ),
    );
    rules.add(
      Row(
        children: [
          (RegExp('(?=.*?[A-Z])').hasMatch(_password))
              ? Icon(
                  Icons.check,
                  size: ScreenUtil().setWidth(16),
                  color: Color(0xff215274),
                )
              : Icon(
                  Icons.remove,
                  size: ScreenUtil().setWidth(16),
                  color: Color(0xff2A6E91),
                ),
          SizedBox(
            width: ScreenUtil().setWidth(4),
          ),
          Text('Include at least one uppercase letter (A-Z)',
              style: TextStyle(
                  fontSize: ScreenUtil().setSp(12), color: Color(0xff2A6E91)))
        ],
      ),
    );
    rules.add(
      Row(
        children: [
          (RegExp('(?=.*?[0-9])').hasMatch(_password))
              ? Icon(
                  Icons.check,
                  size: ScreenUtil().setWidth(16),
                  color: Color(0xff215274),
                )
              : Icon(
                  Icons.remove,
                  size: ScreenUtil().setWidth(16),
                  color: Color(0xff2A6E91),
                ),
          SizedBox(
            width: ScreenUtil().setWidth(4),
          ),
          Text('Include at least one number (0-9)',
              style: TextStyle(
                  fontSize: ScreenUtil().setSp(12), color: Color(0xff2A6E91)))
        ],
      ),
    );
    return rules;
  }

  InputDecoration _getInputDecorationPassword(String text) {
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
      filled: true,
      hintStyle: TextStyle(fontSize: 16.0, color: Color(0xffBFCFCE)),
      hintText: text,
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

  void showError(String? message) {
    _scaffoldKey.currentState!.showSnackBar(SnackBar(
      content: Text(
        '${message ?? "Empty"}',
        style: TextStyle(
          fontSize: 20,
        ),
        textAlign: TextAlign.center,
      ),
    ));
  }
}
