import 'dart:ui';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getwidget/getwidget.dart';
import 'package:styled_text/styled_text.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/data/response/deal_detail_response.dart';
import 'package:vendeex_mobile_app/ui/deals/deals_main_bloc.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class DealsClaimPage extends StatefulWidget {
  final Deal deals;
  final bool isAnswerClaim;

  const DealsClaimPage(
      {Key? key, required this.deals, this.isAnswerClaim = false})
      : super(key: key);

  @override
  _DealsClaimState createState() => _DealsClaimState();
}

class _DealsClaimState extends WidgetSate<DealsClaimPage, DealsMainBloc>
    with TickerProviderStateMixin {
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
      if (data is ClaimDealsSuccess) {
        Navigator.of(context).pop({'isUpdate': true});
      }
    });
    super.initState();
  }

  sendClaim(Map<String, dynamic> json) {
    if (_fbKey.currentState!.saveAndValidate()) {
      var dealId = widget.deals.id;
      var description =
          json["description"] != null ? json["description"] : "Empty";

      if (widget.isAnswerClaim) {
        bloc!.claimAnswerDeal(dealId!, description);
      } else {
        bloc!.claimDeal(dealId!, description);
      }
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
        color: Color(0xff131415),
        fontSize: ScreenUtil().setSp(16),
        fontWeight: FontWeight.w300,
        fontFamily: 'Nunito');
    return Scaffold(
        key: _scaffoldKey,
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          elevation: 3.0,
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: btnBack),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Claim',
            style: TextStyle(
                color: Color(0xff131415),
                fontSize: ScreenUtil().setSp(20),
                fontWeight: FontWeight.w700),
          ),
        ),
        body: Container(
          color: Colors.white,
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                    width: double.infinity,
                    margin: EdgeInsets.all(ScreenUtil().setWidth(16)),
                    color: Color(0xffF5FBFF),
                    padding: EdgeInsets.all(ScreenUtil().setWidth(8)),
                    child: Row(
                      children: [
                        SvgPicture.asset("assets/icon_dispute.svg"),
                        SizedBox(
                          width: ScreenUtil().setWidth(16),
                        ),
                        StyledText(
                          text: "How can we help you?",
                          maxLines: 2,
                          style: TextStyle(
                              fontSize: ScreenUtil().setSp(16),
                              fontWeight: FontWeight.w700,
                              color: Color(0xff215274)),
                          styles: {
                            'b': TextStyle(fontWeight: FontWeight.bold),
                          },
                        ),
                      ],
                    )),
                Padding(
                  padding: EdgeInsets.only(
                      top: ScreenUtil().setHeight(24),
                      left: ScreenUtil().setWidth(16),
                      right: ScreenUtil().setWidth(16),
                      bottom: ScreenUtil().setHeight(24)),
                  child: FormBuilder(
                    key: _fbKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Claim',
                          style: titleStyle,
                        ),
                        SizedBox(
                          height: ScreenUtil().setHeight(4),
                        ),
                        FormBuilderTextField(
                          name: "description",
                          style: textRegisterStyle,
                          textAlign: TextAlign.start,
                          textCapitalization: TextCapitalization.sentences,
                          maxLength: 256,
                          minLines: 4,
                          maxLines: 4,
                          decoration: _getInputDecoration(
                            "Help us by explaining your score…",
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
                          height: ScreenUtil().setHeight(22),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                            left: ScreenUtil().setWidth(24),
                            right: ScreenUtil().setWidth(24),
                          ),
                          child: GFButton(
                            onPressed: () {
                              sendClaim(_fbKey.currentState!.value);
                            },
                            fullWidthButton: true,
                            child: Text('Send Claim',
                                style: TextStyle(
                                  color: Color(0xffffffff),
                                  fontSize: ScreenUtil().setSp(17),
                                  fontWeight: FontWeight.w700,
                                )),
                            shape: GFButtonShape.standard,
                            color: Color(0xff2BB473),
                            size: ScreenUtil().setWidth(48),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          height: MediaQuery.of(context).size.height,
        ));
  }

  @override
  void dispose() {
    super.dispose();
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
}
