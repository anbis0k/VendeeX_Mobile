import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getwidget/getwidget.dart';

import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/report.dart';
import 'package:vendeex_mobile_app/ui/home/home_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class ReportPage extends StatefulWidget {
  final Report report;

  const ReportPage({Key? key, required this.report}) : super(key: key);

  @override
  _ReportState createState() => _ReportState();
}

class _ReportState extends WidgetSate<ReportPage, HomeBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if (data is SendReportSuccess) {
        goBack(context);
      }
    });
    super.initState();
  }

  nextFunction() {
    if (_fbKey.currentState!.saveAndValidate()) {
      var report = Report.fromJson(_fbKey.currentState!.value);
      bloc!.sendReport(Report(
          type: widget.report.type,
          id: widget.report.id,
          description: report.description,
          email: report.email,
          title: report.title));
    }
  }

  goBack(BuildContext context) {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    TextStyle titleStyle = TextStyle(
        color: Color(0xff215274),
        fontSize: ScreenUtil().setSp(14),
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w700);
    TextStyle fieldStyle = TextStyle(
        color: Color(0xff131415),
        fontSize: ScreenUtil().setSp(16),
        fontWeight: FontWeight.w300,
        fontFamily: 'Nunito');
    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 1.0,
        title: SvgPicture.asset(
          "assets/logo_VendeeX.svg",
          height: ScreenUtil().setWidth(32),
          fit: BoxFit.fitHeight,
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
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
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
                                initialValue: widget.report.toJson(),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Title',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderTextField(
                                      name: "title",
                                      style: fieldStyle,
                                      maxLines: 2,
                                      minLines: 1,
                                      readOnly: true,
                                      textCapitalization:
                                          TextCapitalization.sentences,
                                      decoration: _getInputDecoration("Title"),
                                      keyboardType: TextInputType.text,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(14),
                                    ),
                                    Text(
                                      "Email",
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderTextField(
                                      name: "email",
                                      style: fieldStyle,
                                      maxLines: 1,
                                      decoration:
                                          _getInputDecoration('Your email'),
                                      inputFormatters: [
                                        LengthLimitingTextInputFormatter(128),
                                      ],
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(context),
                                        FormBuilderValidators.email(context),
                                      ]),
                                      keyboardType: TextInputType.emailAddress,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(8),
                                    ),
                                    Text(
                                      'Description',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderTextField(
                                      name: "description",
                                      style: textRegisterStyle,
                                      textAlign: TextAlign.start,
                                      textCapitalization:
                                          TextCapitalization.sentences,
                                      maxLength: 256,
                                      minLines: 4,
                                      maxLines: 4,
                                      decoration: _getInputDecoration(
                                        "Describe your request...",
                                      ),
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(context),
                                        FormBuilderValidators.maxLength(
                                          context,
                                          256,
                                        ),
                                      ]),
                                      keyboardType: TextInputType.text,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(8),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      width: MediaQuery.of(context).size.width,
                      height: ScreenUtil().setHeight(100),
                      padding: EdgeInsets.only(
                        left: ScreenUtil().setWidth(16),
                        right: ScreenUtil().setWidth(16),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Expanded(
                            child: GFButton(
                              onPressed: () {
                                goBack(context);
                              },
                              fullWidthButton: true,
                              child: Text('Cancel',
                                  style: TextStyle(
                                    color: primary,
                                    fontSize: ScreenUtil().setSp(17),
                                    fontWeight: FontWeight.w700,
                                  )),
                              color: primary,
                              type: GFButtonType.outline,
                              size: ScreenUtil().setWidth(50),
                            ),
                          ),
                          SizedBox(
                            width: ScreenUtil().setWidth(8),
                          ),
                          Expanded(
                            child: GFButton(
                              onPressed: () {
                                nextFunction();
                              },
                              fullWidthButton: true,
                              child: Text('Send Report',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: ScreenUtil().setSp(17),
                                    fontWeight: FontWeight.w700,
                                  )),
                              type: GFButtonType.solid,
                              color: primary,
                              size: ScreenUtil().setWidth(50),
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

  @override
  void dispose() {
    super.dispose();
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
          fontSize: 20,
        ),
        textAlign: TextAlign.center,
      ),
    ));
  }
}
