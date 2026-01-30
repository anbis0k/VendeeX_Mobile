import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_phone_field/form_builder_phone_field.dart';
import 'package:getwidget/getwidget.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/register_user.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/ui/auth/LegalStaffPage.dart';
import 'package:vendeex_mobile_app/ui/auth/register_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';
import 'package:flutter_svg/flutter_svg.dart';

class RegisterStepTwoPage extends StatefulWidget {
  final RegisterUser registerUser;
  final int type;

  const RegisterStepTwoPage({Key? key, required this.registerUser, required this.type})
      : super(key: key);

  @override
  _RegisterStepTwoState createState() => _RegisterStepTwoState(registerUser);
}

class _RegisterStepTwoState
    extends WidgetSate<RegisterStepTwoPage, RegisterBloc> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();
  bool isEnabled = false;
  final String assetLogo = 'assets/logo.svg';
  final RegisterUser registerUser;
  bool _obscureText = true;
  String _password = '';

  _RegisterStepTwoState(this.registerUser);

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) showError(data.message??"");
      if (data is RequestRegister) {
        // if (!data.registerResponse.isEmailVerified) {
        //   showError(S.of(context).needVerifyEmail);
        // }
        goToWelcomePage(context);
      }
    });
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

  registerFunction(Map<String, dynamic> json) {
    print("Value - $json");
    RegisterUser _registerUser = RegisterUser.fromJson(json);
    registerUser.email = _registerUser.email;
    registerUser.password = _registerUser.password;
    registerUser.phone = _registerUser.phone;
    if (widget.type != 0) registerUser.username = _registerUser.username;
    goToLegalStaffPage(context);
  }

  goToLegalStaffPage(
    BuildContext context,
  ) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(child: LegalStaffPage())),
    );
    if (results != null && results.containsKey('isAccept')) {
      bloc!.register(registerUser);
    }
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
                text: "2",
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
                              width: (MediaQuery.of(context).size.width -
                                  ScreenUtil().setWidth(35)),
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
                                      color: Color(0xff2A6E91),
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
                                          color: Color(0xff2A6E91),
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
                              Text(
                                "You are almost done!  Please finish Sign Up form to continue to VendeeX.",
                                maxLines: 3,
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                  color: Color(0xff6C757D),
                                  fontSize: ScreenUtil().setSp(14),
                                ),
                              ),
                              Expanded(child: Container())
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
                                Visibility(
                                    visible: widget.type != 0,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Administrator of Vendee Account",
                                          style: titleStyle,
                                        ),
                                        SizedBox(
                                          height: ScreenUtil().setHeight(4),
                                        ),
                                        FormBuilderTextField(
                                          name: "username",
                                          style: fieldStyle,
                                          maxLines: 1,
                                          decoration: _getInputDecoration(
                                              'VendeeX Username'),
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
                                          keyboardType: TextInputType.text,
                                        ),
                                        SizedBox(
                                          height: ScreenUtil().setHeight(14),
                                        ),
                                      ],
                                    )),
                                Text(
                                  (widget.type == 0)
                                      ? 'Phone'
                                      : "Mobile Phone for Vx Administrator",
                                  style: titleStyle,
                                ),
                                SizedBox(
                                  height: ScreenUtil().setHeight(4),
                                ),
                                FormBuilderPhoneField(
                                  name: "phone",
                                  style: fieldStyle,
                                  cursorColor: secondPrimary,
                                  priorityListByIsoCode: ['AU'],
                                  defaultSelectedCountryIsoCode: 'AU',
                                  decoration: _getInputDecoration('Phone',
                                      leftPadding: 0),
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(20),
                                  ],
                                    validator: FormBuilderValidators.compose([
                                    FormBuilderValidators.required(context,
                                        errorText:
                                            S.of(context).fieldCannotBeEmpty),
                                    FormBuilderValidators.numeric(context,
                                        errorText:
                                            S.of(context).invalidPhoneNumber),
                                  ]),
                                  keyboardType: TextInputType.phone,
                                ),
                                SizedBox(
                                  height: ScreenUtil().setHeight(14),
                                ),
                                Text(
                                  (widget.type == 0)
                                      ? S.of(context).email
                                      : "eMail of Vx Administrator",
                                  style: titleStyle,
                                ),
                                SizedBox(
                                  height: ScreenUtil().setHeight(4),
                                ),
                                FormBuilderTextField(
                                  name: "email",
                                  style: fieldStyle,
                                  maxLines: 1,
                                  decoration: _getInputDecoration(
                                      (widget.type == 0)
                                          ? 'email@example.com'
                                          : "admin_email@example.com"),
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
                                  textCapitalization:
                                  TextCapitalization.none,
                                  keyboardType: TextInputType.emailAddress,
                                ),
                                SizedBox(
                                  height: ScreenUtil().setHeight(14),
                                ),
                                Text(
                                  S.of(context).password,
                                  style: titleStyle,
                                ),
                                SizedBox(
                                  height: ScreenUtil().setHeight(4),
                                ),
                                FormBuilderTextField(
                                  name: "password",
                                  obscureText: _obscureText,
                                  maxLines: 1,
                                  style: fieldStyle,
                                  decoration: _getInputDecorationPassword(),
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
                                SizedBox(height: ScreenUtil().setWidth(14)),
                                Text(
                                  'Passwords must:',
                                  style: titleStyle,
                                ),
                                SizedBox(
                                  height: ScreenUtil().setHeight(4),
                                ),
                                ...rulesPassword()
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
                                ? () =>
                                    registerFunction(_fbKey.currentState!.value)
                                : null,
                            fullWidthButton: true,
                            child: Text('Legal Stuff You Must Accept',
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
      hintStyle: TextStyle(fontSize: 16.0, color: Color(0xffBFCFCE)),
      hintText: S.of(context).password,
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
        message != null ? message : "",
        style: TextStyle(
          fontSize: 20,
        ),
        textAlign: TextAlign.center,
      ),
    ));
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
}
