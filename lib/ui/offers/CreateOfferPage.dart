import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:getwidget/getwidget.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/create_offer.dart';
import 'package:vendeex_mobile_app/ui/offers/CreateOfferTwoPage.dart';
import 'package:vendeex_mobile_app/ui/offers/create_offer_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';

class CreateOfferPage extends StatefulWidget {
  const CreateOfferPage({
    Key? key,
    required this.requestItem,
  }) : super(key: key);

  final RequestItem requestItem;

  @override
  _CreateOfferState createState() => _CreateOfferState();
}

class _CreateOfferState extends WidgetSate<CreateOfferPage, CreateOfferBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();

  bool isEnabled = false;
  bool isDelivery = true;
  List<dynamic> images = [];
  int price = 0;
  int delivery = 0;
  bool isCharitable = false;
  late UserProfile mUserProfile;
  final TextEditingController _controllerPostalCode = TextEditingController();
  CreateOffer mCreateOffer = CreateOffer();

  @override
  void initState() {
    mCreateOffer.title = widget.requestItem.title;
    mCreateOffer.description = widget.requestItem.description;
    mCreateOffer.brand = widget.requestItem.brand;
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if (data is CreateOfferSuccess) {
        if (images.isNotEmpty) {
          bloc!.uploadImages(images, data.createOfferResponse.id!);
        } else {
          Navigator.of(context).pop({'isUpdate': true});
        }
      } else if (data is Success) {
        Navigator.of(context).pop({'isUpdate': true});
      } else if (data is Profile) {
        mUserProfile = data.userProfile;
        setState(() {
          _controllerPostalCode.text = mUserProfile.postalcode!;
        });
      }
    });
    bloc!.getProfile();
    super.initState();
  }

  nextFunction(Map<String, dynamic> json) {
    print("Value - $json");
    if (_fbKey.currentState!.saveAndValidate()) {
      mCreateOffer.title = json["title"];
      mCreateOffer.description = json["description"];
      mCreateOffer.brand = json["brand"];
      mCreateOffer.postcode = json["postcode"];
      mCreateOffer.requestId = widget.requestItem.id;
      mCreateOffer.actionType = widget.requestItem.actionType;
      openStepTwo();
    }
  }

  openStepTwo() async {
    final results = await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => ThemeConsumer(
                    child: CreateOfferTwoPage(
                  createOffer: mCreateOffer,
                  requestItem: widget.requestItem,
                ))));

    if (results != null && results.containsKey('createOffer')) {
      setState(() {
        mCreateOffer = results['createOffer'];
      });
    }
  }

  goBack(BuildContext context) {
    Navigator.pop(context);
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
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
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
                      text: '/3',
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
                child: Column(
                  children: <Widget>[
                    Container(
                      height: ScreenUtil().setHeight(8),
                      color: Color(0xffE8EEF4),
                      width: MediaQuery.of(context).size.width,
                      alignment: Alignment.centerLeft,
                      child: Container(
                          height: ScreenUtil().setHeight(8),
                          width: (MediaQuery.of(context).size.width / 3),
                          decoration: BoxDecoration(
                            color: Color(0xff215274),
                            borderRadius: BorderRadius.only(
                                bottomRight:
                                    Radius.circular(ScreenUtil().setWidth(4)),
                                topRight:
                                    Radius.circular(ScreenUtil().setWidth(4))),
                          )),
                    ),
                    Container(
                      padding: EdgeInsets.only(
                          left: ScreenUtil().setWidth(16),
                          top: ScreenUtil().setHeight(23),
                          right: ScreenUtil().setWidth(16)),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                  child: Text(
                                "Create new offer",
                                style: TextStyle(
                                    color: colorText,
                                    fontSize: ScreenUtil().setSp(34),
                                    fontWeight: FontWeight.w700),
                              ))
                            ],
                          ),
                          Row(
                            children: [
                              Expanded(
                                  child: Text(
                                "for \"${widget.requestItem.title}\"",
                                maxLines: 2,
                                style: TextStyle(
                                    color: colorText,
                                    fontSize: ScreenUtil().setSp(17),
                                    fontWeight: FontWeight.w700),
                              ))
                            ],
                          )
                        ],
                      ),
                    ),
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
                                onChanged: () {
                                  if (_fbKey.currentState!.saveAndValidate()) {
                                    enableButton();
                                  } else {
                                    disableButton();
                                  }
                                },
                                initialValue: {
                                  if (mCreateOffer.title != null)
                                    "title": mCreateOffer.title.toString(),
                                  if (mCreateOffer.description != null)
                                    "description":
                                        mCreateOffer.description.toString(),
                                  if (mCreateOffer.brand != null)
                                    "brand": mCreateOffer.brand.toString(),
                                },
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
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
                                      textCapitalization:
                                          TextCapitalization.sentences,
                                      maxLength: 80,
                                      decoration:
                                          _getInputDecoration("Title of offer"),
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(context),
                                        FormBuilderValidators.maxLength(
                                          context,
                                          80,
                                        ),
                                      ]),
                                      keyboardType: TextInputType.text,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(8),
                                    ),
                                    Text(
                                      'Offer Description',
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
                                        "Describe your offer...",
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
                                    Text(
                                      'Brand',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderTextField(
                                      name: "brand",
                                      style: textRegisterStyle,
                                      textCapitalization:
                                          TextCapitalization.sentences,
                                      decoration:
                                          _getInputDecoration("Title of Brand"),
                                      maxLength: 40,
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.maxLength(
                                          context,
                                          40,
                                        ),
                                      ]),
                                      keyboardType: TextInputType.text,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(24),
                                    ),
                                    Text(
                                      "ZIP / Postal Code",
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderTextField(
                                      name: "postcode",
                                      style: fieldStyle,
                                      maxLines: 1,
                                      controller: _controllerPostalCode,
                                      textCapitalization:
                                          TextCapitalization.words,
                                      decoration:
                                          _getInputDecoration("E.g. 10010"),
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(context,
                                            errorText: S
                                                .of(context)
                                                .fieldCannotBeEmpty),
                                        FormBuilderValidators.maxLength(
                                          context,
                                          15,
                                          errorText: "Invalid code",
                                        ),
                                        FormBuilderValidators.minLength(
                                          context,
                                          4,
                                          errorText: "Invalid code",
                                        ),
                                      ]),
                                      keyboardType:
                                          TextInputType.numberWithOptions(
                                              signed: true),
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(24),
                                    ),
                                    Container(
                                      child: Row(
                                        children: [
                                          GFCheckbox(
                                            size: ScreenUtil().setWidth(18),
                                            type: GFCheckboxType.square,
                                            activeIcon: SvgPicture.asset(
                                                'assets/icon_selected_checkbox.svg'),
                                            inactiveIcon: SvgPicture.asset(
                                                'assets/icon_selected_checkbox_h.svg'),
                                            onChanged: (value) {
                                              setState(() {
                                                mCreateOffer.isNew =
                                                    value ? 1 : 2;
                                              });
                                            },
                                            value: mCreateOffer.isNew == 1,
                                          ),
                                          SizedBox(
                                            width: ScreenUtil().setWidth(16),
                                          ),
                                          Text('Is New', style: fieldStyle)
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
                    ),
                    Container(
                      width: MediaQuery.of(context).size.width,
                      height: ScreenUtil().setHeight(100),
                      padding: EdgeInsets.only(
                        left: ScreenUtil().setWidth(16),
                        right: ScreenUtil().setWidth(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          GFButton(
                            onPressed: isEnabled
                                ? () => nextFunction(_fbKey.currentState!.value)
                                : null,
                            fullWidthButton: true,
                            child: Text('Next',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: ScreenUtil().setSp(17),
                                  fontWeight: FontWeight.w700,
                                )),
                            shape: GFButtonShape.standard,
                            color: primary,
                            size: ScreenUtil().setWidth(50),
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
