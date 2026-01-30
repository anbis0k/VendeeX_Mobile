import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_phone_field/form_builder_phone_field.dart';
import 'package:getwidget/getwidget.dart';

import 'package:sprintf/sprintf.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/edit_profile_data.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/ui/auth/ConfirmCodePage.dart';
import 'package:vendeex_mobile_app/ui/profile/edit_my_contacts_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class EditMyContactsPage extends StatefulWidget {
  final String phoneUser;
  final String email;

  EditMyContactsPage({required this.phoneUser, required this.email});

  @override
  _EditMyContactsState createState() => _EditMyContactsState(phoneUser, email);
}

class _EditMyContactsState
    extends WidgetSate<EditMyContactsPage, EditMyContactsBloc> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKeyPhone = GlobalKey<FormBuilderState>();
  final GlobalKey<FormBuilderState> _fbKeyEmail = GlobalKey<FormBuilderState>();
  final String assetBack = 'assets/ic_back.svg';
  final TextEditingController _controllerEmail = TextEditingController();
    late TextEditingController _controllerPhone;
  late final String phoneUser;
  late final String email;
  bool isEnabledPhone = false;
  bool isEnabledEmail = false;
  ChangePhone _changePhone = ChangePhone();
  ChangeEmail _changeEmail = ChangeEmail();
  var _codeController = TextEditingController();

  _EditMyContactsState(this.phoneUser, this.email);

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message??"");
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {
          goToLogin(context);
        }
      }
      if (data is ChangePhoneSuccess) {
        Navigator.of(context).pop({'isUpdate': true});
      } else if (data is ChangeEmailSuccess) {
        goToLogin(context);
      } else if (data is RequestPhoneVerify) {
        if (data.typeChange == 'phone') {
          _changePhone.token = data.token;
          goToConfirmCode(TypeConfirm.ChangePhone);
        } else if (data.typeChange == 'email') {
          _changeEmail.token = data.token;
          goToConfirmCode(TypeConfirm.ChangeEmail);
        }
        // showDialogCode(data.typeChange);
      }

    });
    _controllerPhone = TextEditingController(text: phoneUser);
    super.initState();
  }

  enablePhoneButton() {
    setState(() {
      isEnabledPhone = true;
    });
  }

  disablePhoneButton() {
    setState(() {
      isEnabledPhone = false;
    });
  }

  enableEmailButton() {
    setState(() {
      isEnabledEmail = true;
    });
  }

  disableEmailButton() {
    setState(() {
      isEnabledEmail = false;
    });
  }

  editPhone() {
    _changePhone.phone =
        _fbKeyPhone.currentState!.fields['phone']!.value;
    bloc!.phoneVerification('phone');
  }

  editEmail() {
    _changeEmail.email =
        _fbKeyEmail.currentState!.fields['email']!.value;
    bloc!.phoneVerification('email');
  }

  @override
  Widget build(BuildContext context) {
    TextStyle fieldStyle = TextStyle(
        color: phoneCodeColor,
        fontSize: ScreenUtil().setSp(16),
        fontFamily: 'Nunito');
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 3.0,
        title: Text(
          "Edit Personal Details",
          style: TextStyle(
              color: Color(0xff131415),
              fontSize: ScreenUtil().setSp(20),
              fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: btnBack),
          onPressed: () => Navigator.pop(context),
        ),
        key: _scaffoldKey,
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
                      width: (MediaQuery.of(context).size.width),
                      height: MediaQuery.of(context).size.height,
                      decoration: BoxDecoration(
                        color: Color(0xffFAFCFC),
                      ),
                    ),
                    SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: EdgeInsets.only(
                                top: ScreenUtil().setHeight(18),
                                left: ScreenUtil().setWidth(24),
                                right: ScreenUtil().setWidth(24),
                                bottom: ScreenUtil().setHeight(18)),
                            child: Column(
                              children: <Widget>[
                                FormBuilder(
                                  key: _fbKeyPhone,
                                  autovalidateMode: AutovalidateMode.disabled,
                                  initialValue: {
                                "phone": phoneUser
                                },
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      SizedBox(
                                        height: ScreenUtil().setHeight(16),
                                      ),
                                      Text(
                                        "Phone",
                                        style: styleTitle(context,
                                            sizeText: ScreenUtil().setSp(12)),
                                      ),
                                      SizedBox(
                                        height: ScreenUtil().setHeight(4),
                                      ),
                                      FormBuilderPhoneField(
                                        name: "phone",
                                        style: fieldStyle,
                                        autocorrect: true,
                                      //  controller: _controllerPhone,

                                        onChanged: (value) {
                                          print(value);
                                        },
                                        //initialValue: phoneUser,
                                        cursorColor: secondPrimary,
                                        priorityListByIsoCode: ['AU'],
                                        defaultSelectedCountryIsoCode: 'AU',
                                        decoration: _getInputDecoration('Phone',
                                            leftPadding: 0),
                                        inputFormatters: [
                                          LengthLimitingTextInputFormatter(20),
                                        ],
                                        validator: FormBuilderValidators.compose([
                                          FormBuilderValidators.numeric(context,
                                              errorText: S
                                                  .of(context)
                                                  .invalidPhoneNumber),
                                        ]),
                                        keyboardType: TextInputType.phone,
                                      ),
                                      SizedBox(
                                        height: ScreenUtil().setHeight(26),
                                      ),
                                      Container(
                                        width:
                                            MediaQuery.of(context).size.width,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: <Widget>[
                                            GFButton(
                                              onPressed: () => editPhone(),
                                              padding: EdgeInsets.only(
                                                right:
                                                    ScreenUtil().setWidth(40),
                                                left: ScreenUtil().setWidth(40),
                                              ),
                                              child: Text(S.of(context).change,
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                  )),
                                              shape: GFButtonShape.pills,
                                              color: Color(0xFF52B04C),
                                              size: ScreenUtil().setWidth(50),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: ScreenUtil().setHeight(26),
                                      ),
                                    ],
                                  ),
                                ),
                                FormBuilder(
                                  key: _fbKeyEmail,
                                  autovalidateMode: AutovalidateMode.disabled,
                                  onChanged: () {
                                    if (_fbKeyEmail.currentState!
                                        .saveAndValidate()) {
                                      enableEmailButton();
                                    } else {
                                      disableEmailButton();
                                    }
                                  },
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      SizedBox(
                                        height: ScreenUtil().setHeight(26),
                                      ),
                                      Text(
                                        "Email:",
                                        style: styleTitle(context),
                                      ),
                                      SizedBox(
                                        height: ScreenUtil().setHeight(4),
                                      ),
                                      FormBuilderTextField(
                                        name: "email",
                                        style: fieldStyle,
                                        initialValue: email,
                                        decoration:
                                            _getInputDecoration("New email"),
                                        validator: FormBuilderValidators.compose([
                                          FormBuilderValidators.email(context),
                                          FormBuilderValidators.maxLength(context,
                                            30,
                                            errorText: sprintf(
                                                S.of(context).lessThanOrEqual,
                                                [30]),
                                          ),
                                        ]),
                                        keyboardType:
                                            TextInputType.emailAddress,
                                      ),
                                      SizedBox(
                                        height: ScreenUtil().setHeight(26),
                                      ),
                                      Container(
                                        width:
                                            MediaQuery.of(context).size.width,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: <Widget>[
                                            GFButton(
                                              onPressed: () => editEmail(),
                                              padding: EdgeInsets.only(
                                                right:
                                                    ScreenUtil().setWidth(40),
                                                left: ScreenUtil().setWidth(40),
                                              ),
                                              child: Text(S.of(context).change,
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                  )),
                                              shape: GFButtonShape.pills,
                                              color: Color(0xFF52B04C),
                                              size: ScreenUtil().setWidth(50),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                inAsyncCall: ((snapshot.hasData && snapshot.data is Loading)));
          }),
    );
  }

  InputDecoration _getInputDecoration(String hintText, {int leftPadding = 16}) {
    return new InputDecoration(
      border: OutlineInputBorder(),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(
            color: Color(0xffBFCFCE), width: ScreenUtil().setWidth(1)),
        borderRadius: BorderRadius.circular(ScreenUtil().setWidth(2)),
      ),
      contentPadding: EdgeInsets.only(
        right: ScreenUtil().setWidth(16.0),
        left: ScreenUtil().setWidth(leftPadding),
      ),
      fillColor: Colors.white,
      filled: true,
      hintText: hintText,
      hintStyle: TextStyle(
          fontSize: 16.0, color: Color(0xffBFCFCE), fontFamily: 'Nunito'),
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

  Future<DateTime?> Function(BuildContext context)? getDatePicker() {
    if (Platform.isIOS) {
      DateTime? value;
      return (context) async {
        await showCupertinoModalPopup(
            context: context,
            useRootNavigator: true,
            builder: (context) {
              return CupertinoDatePicker(
                onDateTimeChanged: (DateTime date) {
                  value = date;
                },
                mode: CupertinoDatePickerMode.date,
                initialDateTime: DateTime(DateTime.now().year - 18,
                    DateTime.now().month, DateTime.now().day),
                maximumYear: DateTime.now().year - 18,
                backgroundColor: Colors.white,
              );
            });
        setState(() {});
        return value;
      };
    } else {
      return null;
    }
  }

  TextStyle styleTitle(BuildContext context, {double sizeText = 13}) {
    return TextStyle(
        fontSize: ScreenUtil().setSp(sizeText),
        color: Color(0xff215274),
        fontWeight: FontWeight.w700);
  }

  TextStyle styleFieldData(BuildContext context) {
    return TextStyle(
        fontSize: ScreenUtil().setSp(15),
        fontWeight: FontWeight.w500,
        color: secondPrimary);
  }

  verifyFunction(String code, String type) {
    if (type == 'phone') {
      _changePhone.code = code;

      bloc!.changePhone(_changePhone);
    } else if (type == 'email') {
      _changeEmail.code = code;
      bloc!.changeEmail(_changeEmail);
    }
  }

  goToConfirmCode(TypeConfirm typeConfirm) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: ConfirmCodePage(
                changeEmail: _changeEmail,
                changePhone: _changePhone,
                typeConfirm: typeConfirm,
              ))),
    );
    if (results != null) {
      if (results.containsKey('isUpdate') && results['isUpdate']) {
        Navigator.of(context).pop({'isUpdate': true});
      } else if (results.containsKey('emailUpdate') && results['emailUpdate']) {
        goToLogin(context);
      }
    }
  }

  void showDialogCode(String type) {
    AwesomeDialog(
      context: context,
      animType: AnimType.SCALE,
      dialogType: DialogType.INFO,
      btnOkText: "Ok",
      btnCancelText: "No Thanks",
      dismissOnBackKeyPress: false,
      dismissOnTouchOutside: false,
      btnOkOnPress: () {
        verifyFunction(_codeController.text, type);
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
}
