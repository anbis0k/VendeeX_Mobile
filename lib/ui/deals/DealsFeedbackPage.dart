import 'dart:ui';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getwidget/getwidget.dart';
import 'package:styled_text/styled_text.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/data/response/deal_detail_response.dart';
import 'package:vendeex_mobile_app/domain/model/deals.dart';
import 'package:vendeex_mobile_app/ui/deals/deals_main_bloc.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class DealsFeedBackPage extends StatefulWidget {
  final Deal deals;

  const DealsFeedBackPage({Key? key, required this.deals}) : super(key: key);

  @override
  _DealsFeedBackState createState() => _DealsFeedBackState();
}

class _DealsFeedBackState extends WidgetSate<DealsFeedBackPage, DealsMainBloc>
    with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();
  double _value = 5.0;

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }if(data is FeedbackDealsSuccess){
        Navigator.of(context).pop({'isUpdate': true});
      }
    });
    super.initState();
  }

  sendFeedback(Map<String, dynamic> json) {
    FeedBackDeal feedBackDeal = FeedBackDeal();
    if (_fbKey.currentState!.saveAndValidate()) {
      feedBackDeal.dealId = widget.deals.id;
      feedBackDeal.description = json["description"]!=null?json["description"]:"Empty";
      feedBackDeal.score = _value.toInt();
      bloc!.feedbackDeals(feedBackDeal);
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
            'Feedback',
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
                Padding(
                  padding: EdgeInsets.all(ScreenUtil().setWidth(24)),
                  child: StyledText(
                    text:widget.deals.role=="Buyer"?
                        "How likely are you recommend <b>Vendor ${widget.deals.vendor!.type==0?widget.deals.vendor!.firstName:widget.deals.vendor!.name}</b> to other Members?":
                    "How likely are you recommend <b>Member ${widget.deals.member!.type==0?widget.deals.member!.firstName:widget.deals.member!.name}</b> to other Vendors?",
                    maxLines: 2,
                    style: TextStyle(
                        fontSize: ScreenUtil().setSp(14),
                        color: Color(0xff6C757D)),
                    styles: {
                      'b': TextStyle(fontWeight: FontWeight.bold),
                    },
                  ),
                ),
                SizedBox(
                  height: ScreenUtil().setHeight(6),
                ),
                SvgPicture.asset(_value < 6
                    ? "assets/smile_detractors.svg"
                    : (_value > 8
                        ? "assets/smile_promoters.svg"
                        : "assets/smile_passives.svg")),
                SizedBox(
                  height: ScreenUtil().setHeight(6),
                ),
                Padding(
                  padding: EdgeInsets.only(
                      left: ScreenUtil().setWidth(24),
                      right: ScreenUtil().setWidth(24),
                      top: ScreenUtil().setHeight(24)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Not likely at all",
                        style: TextStyle(
                            color: Color(0xff6C757D),
                            fontSize: ScreenUtil().setSp(12)),
                      ),
                      Text(
                        "Extremely likely",
                        style: TextStyle(
                            color: Color(0xff6C757D),
                            fontSize: ScreenUtil().setSp(12)),
                      ),
                    ],
                  ),
                ),
                SfSlider(
                  min: 1.0,
                  max: 10.0,
                  value: _value,
                  interval: 1.0,
                  stepSize: 1,
                  activeColor: (_value < 6
                      ? Color(0xffF46767)
                      : (_value > 8 ? Color(0xff2BB473) : Color(0xffF7B500))),
                  inactiveColor: Color(0xffE8EEF4),
                  showLabels: true,
                  onChanged: (dynamic value) {
                    setState(() {
                      _value = value;
                    });
                  },
                ),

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
                          'Feedback',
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
                            FormBuilderValidators.maxLength(context,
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
                              top: ScreenUtil().setHeight(24),
                              bottom: ScreenUtil().setHeight(24)),
                          child: GFButton(
                            onPressed: () {
                              sendFeedback(_fbKey.currentState!.value);
                            },
                            fullWidthButton: true,
                            child: Text('Provide Feedback',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: ScreenUtil().setSp(17),
                                  fontWeight: FontWeight.w700,
                                )),
                            shape: GFButtonShape.standard,
                            color: primary,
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
