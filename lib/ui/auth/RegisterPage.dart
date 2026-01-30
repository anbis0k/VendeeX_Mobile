import 'dart:collection';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_phone_field/form_builder_phone_field.dart';
import 'package:getwidget/components/button/gf_button.dart';
import 'package:getwidget/getwidget.dart';

import 'package:sprintf/sprintf.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/register_user.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/ui/auth/register_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';
import 'package:flutter_svg/flutter_svg.dart';

class RegisterPage extends StatefulWidget {
  final int type;

  const RegisterPage({Key? key, required this.type}) : super(key: key);

  @override
  _RegisterState createState() => _RegisterState();
}

class _RegisterState extends WidgetSate<RegisterPage, RegisterBloc> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();
  bool isEnabled = false;
  final String assetLogo = 'assets/logo.svg';

  HashMap<String, dynamic> countries = HashMap();

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) showError(data.message??"");
      if (data is RequestRegister) {
        // if (!data.registerResponse.isEmailVerified) {
        //   showError(S.of(context).needVerifyEmail);
        // }
       // goToLogin(context);
      } else if (data is Countries) {
        setState(() {
          countries = data.countries;
        });
      }
    });
    bloc!.countries();
    super.initState();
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

  nextFunction(Map<String, dynamic> json) {
    print("Value - $json");
    RegisterUser registerUser = RegisterUser.fromJson(json);
    registerUser.type = widget.type;
    goToRegisterStepTwo(context, registerUser, widget.type);
  }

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
        fontWeight: FontWeight.normal,
        fontFamily: 'Nunito');
    return Scaffold(
      resizeToAvoidBottomInset: true,
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        title: Text(
          (widget.type == 0)
              ? "Personal Registration"
              : (widget.type == 1
                  ? "Business Registration"
                  : "Charity Registration"),
          style: TextStyle(
              color: Color(0xff131415),
              fontSize: ScreenUtil().setSp(20),
              fontWeight: FontWeight.w700),
        ),
        actions: <Widget>[
          Container(
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                text: "1",
                style: TextStyle(
                  fontSize: ScreenUtil().setSp(22),
                  color: Color(0xFF131415),
                ),
                children: <TextSpan>[
                  TextSpan(
                      text: '/2',
                      style: TextStyle(
                        fontSize: ScreenUtil().setSp(17),
                        color: Color(0xFF131415),
                      ))
                ],
              ),
            ),
            alignment: Alignment.center,
            padding: EdgeInsets.only(right: ScreenUtil().setWidth(16)),
          )
        ],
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
                        Container(
                          height: ScreenUtil().setHeight(8),
                          color: Color(0xffE8EEF4),
                          width: MediaQuery.of(context).size.width,
                          alignment: Alignment.centerLeft,
                          child: Container(
                              height: ScreenUtil().setHeight(8),
                              width: (MediaQuery.of(context).size.width / 2),
                              decoration: BoxDecoration(
                                color: Color(0xff215274),
                                borderRadius: BorderRadius.only(
                                    bottomRight: Radius.circular(
                                        ScreenUtil().setWidth(4)),
                                    topRight: Radius.circular(
                                        ScreenUtil().setWidth(4))),
                              )),
                        ),
                        Padding(
                            padding: EdgeInsets.only(
                                left: ScreenUtil().setWidth(16),
                                top: ScreenUtil().setHeight(23),
                                right: ScreenUtil().setWidth(16)),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    SvgPicture.asset(
                                      'assets/oval.svg',
                                      color: Color(0xff2A6E91),
                                      width: ScreenUtil().setWidth(8),
                                      height: ScreenUtil().setWidth(8),
                                    ),
                                    SizedBox(
                                      width: ScreenUtil().setWidth(15),
                                    ),
                                    Expanded(
                                        child: Text(
                                      (widget.type == 0)
                                          ? "Personal Information"
                                          : (widget.type == 1
                                              ? "Business Information"
                                              : "Charity Information"),
                                      style: TextStyle(
                                          color: colorText,
                                          fontSize: ScreenUtil().setSp(17),
                                          fontWeight: FontWeight.w700),
                                    ))
                                  ],
                                ),
                                Row(
                                  children: [
                                    SvgPicture.asset(
                                      'assets/oval.svg',
                                      color: Color(0xffBFCFCE),
                                      width: ScreenUtil().setWidth(8),
                                      height: ScreenUtil().setWidth(8),
                                    ),
                                    SizedBox(
                                      width: ScreenUtil().setWidth(15),
                                    ),
                                    Expanded(
                                        child: Text(
                                      "Finish Registration",
                                      style: TextStyle(
                                          color: Color(0xffBFCFCE),
                                          fontSize: ScreenUtil().setSp(17),
                                          fontWeight: FontWeight.w700),
                                    ))
                                  ],
                                ),
                              ],
                            )),
                        Padding(
                          padding: EdgeInsets.only(
                              left: ScreenUtil().setWidth(16),
                              top: ScreenUtil().setHeight(23),
                              right: ScreenUtil().setWidth(16)),
                          child: Row(
                            children: [
                              Expanded(
                                  child: Text(
                                "Welcome. Tell us a little bit about you.",
                                style: TextStyle(
                                  color: Color(0xff6C757D),
                                  fontSize: ScreenUtil().setSp(14),
                                ),
                              ))
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                              top: ScreenUtil().setHeight(16),
                              left: ScreenUtil().setWidth(16),
                              right: ScreenUtil().setWidth(16),
                              bottom: ScreenUtil().setHeight(16)),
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
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  (widget.type == 0)
                                      ? S.of(context).firstName
                                      : (widget.type == 1
                                          ? "Business Name"
                                          : "Charity Name"),
                                  style: titleStyle,
                                ),
                                SizedBox(
                                  height: ScreenUtil().setHeight(4),
                                ),
                                FormBuilderTextField(
                                  name:
                                      (widget.type == 0) ? "firstName" : "name",
                                  style: fieldStyle,
                                  maxLines: 1,
                                  autofocus: true,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: _getInputDecoration(
                                    (widget.type == 0)
                                        ? 'e.g. Alex'
                                        : (widget.type == 1
                                            ? "e.g. VendeeX"
                                            : "e.g. VendeeX"),
                                  ),
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(30),
                                  ],
                                  validator: FormBuilderValidators.compose([
                                    FormBuilderValidators.required(context,
                                        errorText:
                                            S.of(context).fieldCannotBeEmpty),
                                    FormBuilderValidators.maxLength(context,
                                      30,
                                      errorText: sprintf(
                                          S.of(context).lessThanOrEqual, [30]),
                                    ),
                                  ]),
                                  keyboardType: TextInputType.text,
                                ),
                                SizedBox(
                                  height: ScreenUtil().setHeight(14),
                                ),
                                Text(
                                  (widget.type == 0)
                                      ? S.of(context).lastName
                                      : (widget.type == 1
                                          ? "Business Registration Number"
                                          : "Charity Registration Number"),
                                  style: titleStyle,
                                ),
                                SizedBox(
                                  height: ScreenUtil().setHeight(4),
                                ),
                                FormBuilderTextField(
                                  name: (widget.type == 0)
                                      ? "lastName"
                                      : "registrationNumber",
                                  style: fieldStyle,
                                  maxLines: 1,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: _getInputDecoration(
                                    (widget.type == 0)
                                        ? 'e.g. Smith'
                                        : (widget.type == 1
                                            ? "e.g. 9012345678"
                                            : "e.g. 9012345678"),
                                  ),
                                  validator: FormBuilderValidators.compose( [
                                    FormBuilderValidators.required(context,
                                        errorText:
                                            S.of(context).fieldCannotBeEmpty),
                                    FormBuilderValidators.maxLength(context,
                                      30,
                                      errorText: sprintf(
                                          S.of(context).lessThanOrEqual, [30]),
                                    ),
                                  ]),
                                  keyboardType: TextInputType.text,
                                ),
                                Visibility(
                                  visible: widget.type == 0,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        height: ScreenUtil().setHeight(14),
                                      ),
                                      Text(
                                        S.of(context).userNameForDisplay,
                                        style: titleStyle,
                                      ),
                                      SizedBox(
                                        height: ScreenUtil().setHeight(4),
                                      ),
                                      FormBuilderTextField(
                                        name: "username",
                                        style: fieldStyle,
                                        maxLines: 1,
                                        decoration:
                                            _getInputDecoration('alexsmith'),
                                        inputFormatters: [
                                          LengthLimitingTextInputFormatter(20),
                                        ],
                                        validator: FormBuilderValidators.compose( [
                                          FormBuilderValidators.required(context,
                                              errorText: S
                                                  .of(context)
                                                  .fieldCannotBeEmpty),
                                        ]),
                                        keyboardType: TextInputType.text,
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  height: ScreenUtil().setHeight(14),
                                ),
                                Text("ZIP / Postal Code",
                                  style: titleStyle,
                                ),
                                SizedBox(
                                  height: ScreenUtil().setHeight(4),
                                ),
                                FormBuilderTextField(
                                  name: "postalcode",
                                  style: fieldStyle,
                                  maxLines: 1,
                                  textCapitalization:
                                  TextCapitalization.words,
                                  decoration: _getInputDecoration(
                                      "E.g. 10010"
                                  ),
                                  validator: FormBuilderValidators.compose([
                                    FormBuilderValidators.required(context,
                                        errorText:
                                        S.of(context).fieldCannotBeEmpty),
                                    FormBuilderValidators.maxLength(context,
                                      15,
                                      errorText: "Invalid code",
                                    ),
                                    FormBuilderValidators.minLength(context,
                                      4,
                                      errorText: "Invalid code",
                                    ),
                                  ]),
                                  keyboardType: TextInputType.numberWithOptions(signed: true),
                                ),
                                Visibility(
                                  visible: widget.type != 0,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        height: ScreenUtil().setHeight(14),
                                      ),
                                      Text(
                                        widget.type == 1
                                            ? "Registered Address of Business"
                                            : "Registered Address of Charity",
                                        style: titleStyle,
                                      ),
                                      SizedBox(
                                        height: ScreenUtil().setHeight(4),
                                      ),
                                      FormBuilderTextField(
                                        name: "address",
                                        style: fieldStyle,
                                        minLines: 2,
                                        maxLines: 2,
                                        decoration: _getInputDecoration(
                                            'Country, state/area, street name, office/house number'),
                                        inputFormatters: [
                                          LengthLimitingTextInputFormatter(20),
                                        ],
                                        validator: FormBuilderValidators.compose([
                                          FormBuilderValidators.required(context,
                                              errorText: S
                                                  .of(context)
                                                  .fieldCannotBeEmpty),
                                        ]),
                                        keyboardType: TextInputType.text,
                                      ),
                                      SizedBox(
                                        height: ScreenUtil().setHeight(14),
                                      ),
                                      Text(
                                        "eMail for Official Correspondence",
                                        style: titleStyle,
                                      ),
                                      SizedBox(
                                        height: ScreenUtil().setHeight(4),
                                      ),
                                      FormBuilderTextField(
                                        name: "infoEmail",
                                        style: fieldStyle,
                                        maxLines: 1,
                                        textCapitalization:
                                        TextCapitalization.none,
                                        keyboardType: TextInputType.emailAddress,
                                        decoration: _getInputDecoration(
                                            'business_email@example.com'),
                                        inputFormatters: [
                                          LengthLimitingTextInputFormatter(128),
                                        ],
                                        validator: FormBuilderValidators.compose([
                                          FormBuilderValidators.required(context,
                                              errorText:
                                              S.of(context).fieldCannotBeEmpty),
                                          FormBuilderValidators.email(context,
                                            errorText: S.of(context).emailError,
                                          ),
                                        ]),
                                      ),
                                      SizedBox(
                                        height: ScreenUtil().setHeight(14),
                                      ),
                                      Text(
                                        (widget.type == 1)
                                            ? 'Business Telephone Number'
                                            : 'Office Telephone Number',
                                        style: titleStyle,
                                      ),
                                      SizedBox(
                                        height: ScreenUtil().setHeight(4),
                                      ),
                                      FormBuilderPhoneField(
                                        name: "infoPhone",
                                        style: fieldStyle,
                                        cursorColor: secondPrimary,
                                        priorityListByIsoCode: ['AU'],
                                        defaultSelectedCountryIsoCode: 'AU',
                                        decoration: _getInputDecoration(
                                            'xxxx xxx xxx',
                                            leftPadding: 0),
                                        inputFormatters: [
                                          LengthLimitingTextInputFormatter(20),
                                        ],
                                        validator: FormBuilderValidators.compose([
                                          FormBuilderValidators.required(context,
                                              errorText: S
                                                  .of(context)
                                                  .fieldCannotBeEmpty),
                                          FormBuilderValidators.numeric(context,
                                              errorText: S
                                                  .of(context)
                                                  .invalidPhoneNumber),
                                        ]),
                                        keyboardType: TextInputType.phone,
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: ScreenUtil().setWidth(14)),
                                Text(
                                  S.of(context).country,
                                  style: titleStyle,
                                ),
                                SizedBox(
                                  height: ScreenUtil().setHeight(4),
                                ),
                                FormBuilderDropdown(
                                  name: "countryCode",
                                  style: fieldStyle,
                                  decoration: _getInputDecoration(
                                      S.of(context).country),
                                  validator: FormBuilderValidators.compose([
                                    FormBuilderValidators.required(context,
                                        errorText:
                                            S.of(context).fieldCannotBeEmpty)
                                  ]),
                                  initialValue: 'AU',
                                  // hint: Text(S.of(context).country),
                                  items: countries.entries
                                      .map((country) => DropdownMenuItem(
                                            value: country.key,
                                            child: Text('${country.value}'),
                                          ))
                                      .toList()
                                        ..sort((e1, e2) =>
                                            e1.value!.compareTo(e2.value!)),
                                  // isExpanded: false,
                                  icon: Icon(
                                    Icons.keyboard_arrow_down,
                                    color: Color(0xff2A6E91),
                                  ),
                                  allowClear: true,
                                ),
                                SizedBox(height: ScreenUtil().setWidth(14)),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                              top: ScreenUtil().setHeight(0),
                              left: ScreenUtil().setWidth(16),
                              right: ScreenUtil().setWidth(16),
                              bottom: ScreenUtil().setHeight(0)),
                          child: GFButton(
                            onPressed: isEnabled
                                ? () => nextFunction(_fbKey.currentState!.value)
                                : null,
                            fullWidthButton: true,
                            child: Text('Next',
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
                    ),
                  ),
                ),
                inAsyncCall: (snapshot.hasData && snapshot.data is Loading));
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
}
