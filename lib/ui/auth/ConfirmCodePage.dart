import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/edit_profile_data.dart';
import 'package:vendeex_mobile_app/domain/model/verify_code.dart';
import 'package:vendeex_mobile_app/ui/auth/confirm_code_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class ConfirmCodePage extends StatefulWidget {
  final VerifyCode? verifyCode;
  final TypeConfirm typeConfirm;
  final ChangePhone? changePhone;
  final ChangeEmail? changeEmail;
  final bool isRouteCommunity;
  final ChangePassword? changePassword;

  const ConfirmCodePage(
      {Key? key,
      this.verifyCode,
      this.typeConfirm = TypeConfirm.LogIn,
      this.changePhone,
      this.changeEmail,
      this.isRouteCommunity = false,
      this.changePassword})
      : super(key: key);

  @override
  _ConfirmCodeState createState() => _ConfirmCodeState(verifyCode, typeConfirm,
      changePhone, changeEmail, isRouteCommunity, changePassword);
}

class _ConfirmCodeState extends WidgetSate<ConfirmCodePage, ConfirmCodeBloc> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  TextEditingController textEditingController = TextEditingController();
  String currentText = "";
  final VerifyCode? verifyCode;
  final TypeConfirm typeConfirm;
  final ChangePhone? changePhone;
  final ChangeEmail? changeEmail;
  final bool isRouteCommunity;
  final ChangePassword? changePassword;

  _ConfirmCodeState(this.verifyCode, this.typeConfirm, this.changePhone,
      this.changeEmail, this.isRouteCommunity, this.changePassword);

  verifyFunction(String code) {
    if (typeConfirm == TypeConfirm.VerifyPhone) {
      verifyCode?.code = code;
      bloc!.verifyCodePhone(verifyCode!);
    } else if (typeConfirm == TypeConfirm.ChangeEmail) {
      changeEmail?.code = code;
      bloc!.changeEmail(changeEmail!);
    } else if (typeConfirm == TypeConfirm.ChangePhone) {
      changePhone?.code = code;
      bloc!.changePhone(changePhone!);
    } else if (typeConfirm == TypeConfirm.ChangePassword) {
      changePassword?.code = code;
      bloc!.changePassword(changePassword!);
    } else {
      verifyCode?.code = code;
      bloc!.verifyCode(verifyCode!);
    }
  }

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) showError(data.message);
      if (data is RequestVerify) {
        goToHome(context, page: isRouteCommunity ? 3 : 0);
      } else if (data is RequestVerifyPhone) {
        Navigator.of(context).pop({"isUpdate": true});
      } else if (data is ChangePhoneSuccess) {
        Navigator.of(context).pop({'isUpdate': true});
      } else if (data is ChangeEmailSuccess) {
        Navigator.of(context).pop({'emailUpdate': true});
      } else if (data is ChangePasswordSuccess) {
        Navigator.of(context).pop({"isUpdate": true});
      }
    });
    super.initState();
  }

  registerFunction(String code) {}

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
      backgroundColor: Colors.white,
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
                child: SingleChildScrollView(
                  child: Container(
                    decoration: BoxDecoration(color: Color(0xffffffff)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Padding(
                          padding: EdgeInsets.only(
                              left: ScreenUtil().setWidth(16),
                              top: ScreenUtil().setHeight(23),
                              right: ScreenUtil().setWidth(16),
                              bottom: ScreenUtil().setHeight(16)),
                          child: Row(
                            children: [
                              Expanded(
                                  child: Text(
                                "Confirm your code",
                                style: TextStyle(
                                    color: colorText,
                                    fontSize: ScreenUtil().setSp(34),
                                    fontWeight: FontWeight.w700),
                              ))
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                            left: ScreenUtil().setWidth(16),
                            right: ScreenUtil().setWidth(16),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                  child: Text(
                                "We’ve sent you a confirmation code to your email. Please enter it below.",
                                style: TextStyle(
                                  color: Color(0xff6C757D),
                                  fontSize: ScreenUtil().setSp(14),
                                ),
                              ))
                            ],
                          ),
                        ),
                        Center(
                          child: Padding(
                              padding: EdgeInsets.only(
                                  top: ScreenUtil().setHeight(55),
                                  left: ScreenUtil().setWidth(16),
                                  right: ScreenUtil().setWidth(16),
                                  bottom: ScreenUtil().setHeight(16)),
                              child: Row(
                                children: [
                                  Expanded(
                                      flex: 3,
                                      child: PinCodeTextField(
                                        appContext: context,
                                        autoFocus: true,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        textStyle: TextStyle(
                                          color: colorText,
                                          fontSize: ScreenUtil().setSp(34),
                                          fontWeight: FontWeight.w700,
                                        ),
                                        pastedTextStyle: TextStyle(
                                          color: colorText,
                                          fontWeight: FontWeight.w700,
                                        ),
                                        length: 4,
                                        enableActiveFill: true,
                                        obscureText: false,
                                        animationType: AnimationType.fade,
                                        pinTheme: PinTheme(
                                          shape: PinCodeFieldShape.box,
                                          borderRadius: BorderRadius.circular(
                                              ScreenUtil().setWidth(2)),
                                          borderWidth: ScreenUtil().setWidth(1),
                                          activeFillColor: Color(0xffFAFCFC),
                                          inactiveFillColor: Color(0xffFAFCFC),
                                          selectedFillColor: Color(0xffFAFCFC),
                                          disabledColor: Color(0xffE8EEF4),
                                          fieldHeight:
                                              ScreenUtil().setHeight(88),
                                          fieldWidth: ScreenUtil().setWidth(48),
                                          activeColor: Color(0xffE8EEF4),
                                          inactiveColor: Color(0xffE8EEF4),
                                          selectedColor: Color(0xff2A6E91),
                                        ),
                                        animationDuration:
                                            Duration(milliseconds: 300),
                                        controller: textEditingController,
                                        keyboardType: TextInputType.number,
                                        onCompleted: (v) {
                                          print("Completed");
                                          verifyFunction(v.toString());
                                          textEditingController.clear();
                                        },
                                        onChanged: (value) {
                                          print(value);
                                          setState(() {
                                            currentText = value;
                                          });
                                        },
                                      )),
                                ],
                              )),
                        ),
                        SizedBox(
                          height: ScreenUtil().setHeight(55),
                        ),
                        GestureDetector(
                          onTap: () {},
                          child: RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              text: 'Didn’t received the code?',
                              style: TextStyle(
                                  color: Color(0xff6C757D),
                                  fontSize: ScreenUtil().setSp(14)),
                              children: <TextSpan>[
                                TextSpan(text: '\n'),
                                TextSpan(
                                    text: 'Send code again',
                                    style: TextStyle(
                                      fontSize: ScreenUtil().setSp(17),
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF215274),
                                    ))
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: ScreenUtil().setWidth(16)),
                      ],
                    ),
                  ),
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

enum TypeConfirm {
  LogIn,
  VerifyPhone,
  ChangePhone,
  ChangeEmail,
  ChangePassword
}
