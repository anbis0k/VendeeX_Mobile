import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_phone_field/form_builder_phone_field.dart';
import 'package:getwidget/getwidget.dart';

import 'package:sprintf/sprintf.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/edit_profile_data.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/ui/profile/edit_my_contacts_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class EditMyInfoContactsPage extends StatefulWidget {
  final String phoneUser;
  final String email;

  EditMyInfoContactsPage({required this.phoneUser, required this.email});

  @override
  _EditMyInfoContactsState createState() => _EditMyInfoContactsState(phoneUser, email);
}

class _EditMyInfoContactsState
    extends WidgetSate<EditMyInfoContactsPage, EditMyContactsBloc> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKeyPhone = GlobalKey<FormBuilderState>();
  final GlobalKey<FormBuilderState> _fbKeyEmail = GlobalKey<FormBuilderState>();
  final String assetBack = 'assets/ic_back.svg';
  final String phoneUser;
  final String email;
  bool isEnabledPhone = false;
  ChangeInfoContact _changeInfoContact = ChangeInfoContact();

  _EditMyInfoContactsState(this.phoneUser, this.email);

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {
          goToLogin(context);
        }
      }
      if (data is ChangeInfo) {
        Navigator.of(context).pop({'isUpdate': true});
      }

    });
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



  editInfo() {
    _changeInfoContact.infoPhone =
        _fbKeyPhone.currentState!.fields['infoPhone']!.value;
    _changeInfoContact.infoEmail =
        _fbKeyPhone.currentState!.fields['infoEmail']!.value;

    bloc!.changeInfo(_changeInfoContact);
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
          "Edit Info Details",
          style: TextStyle(
              color: Color(0xff131415),
              fontSize: ScreenUtil().setSp(20),
              fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: btnBack),
          onPressed: () => Navigator.pop(context),
        ),

        centerTitle: true,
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
                                "infoPhone": phoneUser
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
                                        "Office Telephone Number",
                                        style: styleTitle(context,
                                            sizeText: ScreenUtil().setSp(12)),
                                      ),
                                      SizedBox(
                                        height: ScreenUtil().setHeight(4),
                                      ),
                                      FormBuilderPhoneField(
                                        name: "infoPhone",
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
                                        height: ScreenUtil().setHeight(16),
                                      ),
                                      Text(
                                        "eMail for Official Correspondence",
                                        style: styleTitle(context,
                                            sizeText: ScreenUtil().setSp(12)),
                                      ),
                                      SizedBox(
                                        height: ScreenUtil().setHeight(4),
                                      ),
                                      FormBuilderTextField(
                                        name: "infoEmail",
                                        style: fieldStyle,
                                        initialValue: email,
                                        decoration:
                                        _getInputDecoration("New email"),
                                        validator: FormBuilderValidators.compose([
                                          FormBuilderValidators.email(context),
                                          FormBuilderValidators.maxLength(context,
                                            128,
                                            errorText: sprintf(
                                                S.of(context).lessThanOrEqual,
                                                [128]),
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
                                              onPressed: () => editInfo(),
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




}
