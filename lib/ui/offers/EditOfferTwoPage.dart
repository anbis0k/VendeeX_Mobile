import 'package:intl/intl.dart';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';

import 'package:sprintf/sprintf.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/create_offer.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/ui/GooglePlacePage.dart';
import 'package:vendeex_mobile_app/ui/offers/EditOfferThreePage.dart';
import 'package:vendeex_mobile_app/ui/offers/ManualBoxSizePage.dart';
import 'package:vendeex_mobile_app/ui/offers/create_offer_bloc.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class EditOfferTwoPage extends StatefulWidget {
  const EditOfferTwoPage({
    Key? key,
    required this.editOffer,
  }) : super(key: key);
  final EditOffer editOffer;

  @override
  _EditOfferTwoState createState() => _EditOfferTwoState(editOffer);
}

class _EditOfferTwoState extends WidgetSate<EditOfferTwoPage, CreateOfferBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();
  final TextEditingController _controllerLocation = TextEditingController();
  bool isEnabled = false;
  bool isDelivery = true;
  List<dynamic> images = [];
  num totalCost = 0;
  int delivery = 0;
  bool isCharitable = false;
  late EditOffer mEditOffer;
  OfferBoxItem? manualParameters;
  List<OfferBoxItem> _offerBoxItems = boxDeliveryOptions;
  ScrollController scrollController = ScrollController();

  _EditOfferTwoState(this.mEditOffer);

  @override
  void initState() {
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
      } else if (data is DeliveryPriceSuccess) {
        setState(() {
          _fbKey.currentState!.fields['deliveryCost']!
              .didChange(data.deliveryPrice);
        });
      }
    });
    if (mEditOffer.location != null && mEditOffer.location!.isNotEmpty) {
      _controllerLocation.text = mEditOffer.location!;
      enableButton();
    }
    recountTotalCost();
    super.initState();
  }

  goToManualSizeBox(BuildContext context, OfferBoxItem manual) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: ManualBoxSizePage(
                manualSize: manual,
              ))),
    );
    if (results != null) {
      if (results.containsKey('manualSize')) {
        manualParameters = results['manualSize'];
        manualParameters?.postcode = mEditOffer.postcode;
        manualParameters?.requestId = mEditOffer.requestId;
        _offerBoxItems.forEach((element) {
          element.isSelect = false;
        });
        if (manualParameters != null) bloc!.getDeliveryPrice(manualParameters!);
      }
    }
  }

  goToGooglePlace(BuildContext context) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(child: GooglePlacePage())),
    );
    if (results != null) {
      if (results.containsKey('lat') && results.containsKey('lng')) {
        mEditOffer.coordinates = [results['lng'], results['lat']];
      }

      if (results.containsKey('location')) {
        setState(() {
          mEditOffer.location = results['location'];
          _controllerLocation.text = results['location'];
        });
      }
    }
  }

  nextFunction() {
    openStepThree(mEditOffer);
  }

  openStepThree(EditOffer editOffer) async {
    final results = await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => ThemeConsumer(
                    child: EditOfferThreePage(
                  editOffer: mEditOffer,
                ))));

    if (results != null && results.containsKey('editOffer')) {
      setState(() {
        mEditOffer = results['editOffer'];
      });
    }
  }

  recountTotalCost() {
    if (mEditOffer.actionType == 2) {
      totalCost = (mEditOffer.isPickup! == 1 ? 0 : mEditOffer.deliveryCost!);
    } else if (mEditOffer.actionType == 1) {
      totalCost = (mEditOffer.isPickup == 1 ? 0 : mEditOffer.deliveryCost!) +
          mEditOffer.cost! +
          mEditOffer.deposit!;
    } else {
      totalCost = (mEditOffer.isPickup == 1 ? 0 : mEditOffer.deliveryCost!) +
          mEditOffer.cost!;
    }
  }

  num getNumber(String? value) {
    if (value != null) {
      try {
        return num.parse(value.toString());
      } catch (e) {
        return 0;
      }
    }
    return 0;
  }

  goBack(BuildContext context) {
    Navigator.of(context).pop({'editOffer': mEditOffer});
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
                text: "2",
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
          onPressed: () => goBack(context),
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
                          width: (MediaQuery.of(context).size.width / 2),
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
                                "Complete Offer Info",
                                style: TextStyle(
                                    color: colorText,
                                    fontSize: ScreenUtil().setSp(34),
                                    fontWeight: FontWeight.w700),
                              ))
                            ],
                          ),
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
                                initialValue: {
                                  if (mEditOffer.cost != null &&
                                      mEditOffer.cost! > 0)
                                    "cost": mEditOffer.cost.toString(),
                                  if (mEditOffer.deliveryCost != null &&
                                      mEditOffer.deliveryCost! > 0)
                                    "deliveryCost":
                                        mEditOffer.deliveryCost.toString(),
                                  if (mEditOffer.retailValue != null &&
                                      mEditOffer.retailValue! > 0)
                                    "retailValue":
                                        mEditOffer.retailValue.toString(),
                                  if (mEditOffer.itemCount != null &&
                                      mEditOffer.itemCount !="0")
                                    "itemCount":
                                    mEditOffer.itemCount.toString(),
                                  if (mEditOffer.deposit != null &&
                                      mEditOffer.deposit! > 0)
                                    "deposit": mEditOffer.deposit.toString(),
                                  "date_range": DateTimeRange(
                                      start: (mEditOffer.startTime == null ||
                                          (mEditOffer.startTime != null &&
                                              DateTime.now().isAfter(
                                                  DateTime.parse(
                                                      mEditOffer
                                                          .startTime!))))
                                          ? DateTime.now()
                                          .add(Duration(hours: 1))
                                          : mEditOffer.startTime != null
                                          ? DateTime.parse(
                                          mEditOffer.startTime!)
                                          : DateTime.now()
                                          .add(Duration(hours: 1)),
                                      end: (mEditOffer.endTime == null ||
                                          (mEditOffer.endTime != null &&
                                              DateTime.now().isAfter(
                                                  DateTime.parse(
                                                      mEditOffer.endTime!))))
                                          ? DateTime.now().add(Duration(days: 10))
                                          : mEditOffer.endTime != null
                                          ? DateTime.parse(mEditOffer.endTime!)
                                          : DateTime.now().add(Duration(days: 10))),
                                  "shippingDate": (mEditOffer.shippingDate ==
                                              null ||
                                          DateTime.now().isAfter(DateTime.parse(
                                              mEditOffer.shippingDate!)))
                                      ? DateTime.now().add(Duration(hours: 1))
                                      : DateTime.parse(
                                          mEditOffer.shippingDate!),
                                },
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
                                      'Location/Suburb',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderTextField(
                                      name: "location",
                                      controller: _controllerLocation,
                                      onTap: () {
                                        FocusScope.of(context)
                                            .requestFocus(new FocusNode());
                                        goToGooglePlace(context);
                                      },
                                      style: fieldStyle,
                                      readOnly: true,
                                      showCursor: false,
                                      maxLines: 1,
                                      decoration: _getInputDecoration(
                                        'Location/Suburb',
                                      ),
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(context,
                                            errorText: S
                                                .of(context)
                                                .fieldCannotBeEmpty),
                                      ]),
                                      keyboardType: TextInputType.text,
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
                                                mEditOffer.isNew =
                                                    value ? 1 : 2;
                                              });
                                            },
                                            value: mEditOffer.isNew == 1,
                                          ),
                                          SizedBox(
                                            width: ScreenUtil().setWidth(16),
                                          ),
                                          Text('Is New', style: fieldStyle)
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(24),
                                    ),
                                    Container(
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Expanded(
                                              child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Price Offer',
                                                style: titleStyle,
                                              ),
                                              FormBuilderTextField(
                                                name: "cost",
                                                style: fieldStyle,
                                                readOnly:
                                                    mEditOffer.actionType == 2,
                                                decoration: _getInputDecoration(
                                                    (mEditOffer.actionType != 2)
                                                        ? "10"
                                                        : "\$10",
                                                    isEnabled: (mEditOffer
                                                            .actionType !=
                                                        2),
                                                    isPrice: true),
                                                valueTransformer: (value) {
                                                  if (value != null) {
                                                    try {
                                                      return num.parse(
                                                          value.toString());
                                                    } catch (e) {
                                                      return 0;
                                                    }
                                                  }
                                                  return 0;
                                                },
                                                onChanged: (value) {
                                                  mEditOffer.cost =
                                                      getNumber(value);
                                                  recountTotalCost();
                                                },
                                                validator: FormBuilderValidators
                                                    .compose([
                                                  FormBuilderValidators.numeric(
                                                      context),
                                                  if (mEditOffer.actionType !=
                                                      2)
                                                    FormBuilderValidators.min(
                                                        context, 1),
                                                  FormBuilderValidators
                                                      .maxLength(
                                                    context,
                                                    20,
                                                    errorText: sprintf(
                                                        S
                                                            .of(context)
                                                            .lessThanOrEqual,
                                                        [20]),
                                                  ),
                                                ]),
                                                keyboardType: TextInputType
                                                    .numberWithOptions(
                                                        signed: true),
                                              )
                                            ],
                                          )),
                                          SizedBox(
                                            width: ScreenUtil().setWidth(40),
                                          ),
                                          Expanded(
                                              child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Price Delivery',
                                                style: titleStyle,
                                              ),
                                              FormBuilderTextField(
                                                name: "deliveryCost",
                                                style: fieldStyle,
                                                onChanged: (value) {
                                                  _offerBoxItems
                                                      .forEach((element) {
                                                    element.isSelect = false;
                                                  });
                                                  manualParameters = null;
                                                  mEditOffer.deliveryCost =
                                                      getNumber(value);
                                                  recountTotalCost();
                                                },
                                                readOnly:
                                                    mEditOffer.isPickup == 1,
                                                decoration: _getInputDecoration(
                                                    mEditOffer.isPickup == 1
                                                        ? "\$10"
                                                        : "10",
                                                    isEnabled:
                                                        mEditOffer.isPickup ==
                                                            0,
                                                    isPrice: true),
                                                valueTransformer: (value) {
                                                  if (value != null) {
                                                    try {
                                                      return num.parse(
                                                          value.toString());
                                                    } catch (e) {
                                                      return 0;
                                                    }
                                                  }
                                                  return 0;
                                                },
                                                validator: FormBuilderValidators
                                                    .compose([
                                                  FormBuilderValidators.numeric(
                                                      context),
                                                  FormBuilderValidators
                                                      .maxLength(
                                                    context,
                                                    20,
                                                    errorText: sprintf(
                                                        S
                                                            .of(context)
                                                            .lessThanOrEqual,
                                                        [20]),
                                                  ),
                                                ]),
                                                keyboardType: TextInputType
                                                    .numberWithOptions(
                                                        signed: true),
                                              )
                                            ],
                                          ))
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(24),
                                    ),
                                    Text(
                                      'Quantity of items:',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderTextField(
                                      name: "itemCount",
                                      style: fieldStyle,
                                      decoration:
                                      _getInputDecoration("0",
                                      ),
                                      onChanged: (value) {
                                        mEditOffer.itemCount=(value!=null&&value.toString() != "0")?
                                        value.toString():"0";
                                      },
                                      valueTransformer: (value) {
                                        if (value != null) {
                                          try {
                                            return num.parse(
                                                value.toString());
                                          } catch (e) {
                                            return 0;
                                          }
                                        }
                                        return 0;
                                      },
                                      validator:
                                      FormBuilderValidators
                                          .compose([
                                        FormBuilderValidators
                                            .numeric(context),
                                        FormBuilderValidators
                                            .max(
                                            context,
                                            999
                                        ),
                                      ]),
                                      keyboardType: TextInputType
                                          .numberWithOptions(
                                          signed: true),
                                    ),
                                    Visibility(
                                      child: Container(
                                        margin: EdgeInsets.only(
                                            top: ScreenUtil().setHeight(24)),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            Expanded(
                                                child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'The retail value of this item is:',
                                                  style: titleStyle,
                                                ),
                                                FormBuilderTextField(
                                                  name: "retailValue",
                                                  style: fieldStyle,
                                                  onChanged: (value) {
                                                    mEditOffer.retailValue =
                                                        getNumber(value);
                                                    recountTotalCost();
                                                  },
                                                  decoration:
                                                      _getInputDecoration("10",
                                                          isPrice: true),
                                                  valueTransformer: (value) {
                                                    if (value != null) {
                                                      try {
                                                        return num.parse(
                                                            value.toString());
                                                      } catch (e) {
                                                        return 0;
                                                      }
                                                    }
                                                    return 0;
                                                  },
                                                  validator: FormBuilderValidators.compose([
                                                    FormBuilderValidators
                                                        .numeric(context),
                                                    FormBuilderValidators
                                                        .maxLength(context,
                                                      20,
                                                      errorText: sprintf(
                                                          S
                                                              .of(context)
                                                              .lessThanOrEqual,
                                                          [20]),
                                                    ),
                                                  ]),
                                                  keyboardType: TextInputType
                                                      .numberWithOptions(
                                                          signed: true),
                                                )
                                              ],
                                            )),
                                            SizedBox(
                                              width: ScreenUtil().setWidth(40),
                                            ),
                                            Expanded(child: Container())
                                          ],
                                        ),
                                      ),
                                      visible: mEditOffer.actionType == 2,
                                    ),
                                    Visibility(
                                      child: Container(
                                        margin: EdgeInsets.only(
                                            top: ScreenUtil().setHeight(24)),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            Expanded(
                                                child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Security Deposit',
                                                  style: titleStyle,
                                                ),
                                                FormBuilderTextField(
                                                  name: "deposit",
                                                  style: fieldStyle,
                                                  onChanged: (value) {
                                                    mEditOffer.deposit =
                                                        getNumber(value);
                                                    recountTotalCost();
                                                  },
                                                  decoration:
                                                      _getInputDecoration("10",
                                                          isPrice: true),
                                                  valueTransformer: (value) {
                                                    if (value != null) {
                                                      try {
                                                        return num.parse(
                                                            value.toString());
                                                      } catch (e) {
                                                        return 0;
                                                      }
                                                    }
                                                    return 0;
                                                  },
                                                  validator: FormBuilderValidators.compose([
                                                    FormBuilderValidators
                                                        .numeric(context),
                                                    FormBuilderValidators
                                                        .maxLength(context,
                                                      20,
                                                      errorText: sprintf(
                                                          S
                                                              .of(context)
                                                              .lessThanOrEqual,
                                                          [20]),
                                                    ),
                                                  ]),
                                                  keyboardType: TextInputType
                                                      .numberWithOptions(
                                                          signed: true),
                                                )
                                              ],
                                            )),
                                            Expanded(child: Container())
                                          ],
                                        ),
                                      ),
                                      visible: mEditOffer.actionType == 1,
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
                                                mEditOffer.isPickup =
                                                    value ? 1 : 0;
                                                if (value) {
                                                  _fbKey
                                                      .currentState!
                                                      .fields['deliveryCost']!
                                                      .didChange("");
                                                  mEditOffer.deliveryCost = 0;
                                                  _offerBoxItems
                                                      .forEach((element) {
                                                    element.isSelect = false;
                                                  });
                                                  manualParameters = null;
                                                  recountTotalCost();
                                                }
                                              });
                                            },
                                            value: mEditOffer.isPickup == 1,
                                          ),
                                          SizedBox(
                                            width: ScreenUtil().setWidth(16),
                                          ),
                                          Text('Pick Up, no Delivery',
                                              style: fieldStyle)
                                        ],
                                      ),
                                    ),
                                    Visibility(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            height: ScreenUtil().setHeight(24),
                                          ),
                                          Row(
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  launchURL(
                                                      "https://auspost.com.au/parcels-mail/calculate-postage-delivery-times/#/");
                                                },
                                                child: RichText(
                                                  textAlign: TextAlign.start,
                                                  text: TextSpan(
                                                    text:
                                                        'Get postage estimate:',
                                                    style: TextStyle(
                                                        color:
                                                            Color(0xff131415),
                                                        fontSize: ScreenUtil()
                                                            .setSp(14),
                                                        fontFamily: 'Nunito',
                                                        fontWeight:
                                                            FontWeight.w700),
                                                    children: <TextSpan>[
                                                      TextSpan(
                                                          text: '\nestimate by',
                                                          style: TextStyle(
                                                              color: Color(
                                                                  0xff131415),
                                                              fontSize:
                                                                  ScreenUtil()
                                                                      .setSp(
                                                                          10),
                                                              fontFamily:
                                                                  'Nunito',
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400)),
                                                      TextSpan(
                                                          text:
                                                              " AustraliaPost calculator",
                                                          style: TextStyle(
                                                              color: Color(
                                                                  0xff215274),
                                                              fontSize:
                                                                  ScreenUtil()
                                                                      .setSp(
                                                                          10),
                                                              fontFamily:
                                                                  'Nunito',
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700))
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              Expanded(child: Container()),
                                              Column(
                                                children: [
                                                  GestureDetector(
                                                    child: Column(
                                                      children: [
                                                        Row(
                                                          children: [
                                                            SvgPicture.asset(
                                                              "assets/icon_create.svg",
                                                              color: primary,
                                                            ),
                                                            SizedBox(
                                                              width:
                                                                  ScreenUtil()
                                                                      .setWidth(
                                                                          8),
                                                            ),
                                                            Text(
                                                              manualParameters !=
                                                                      null
                                                                  ? "Edit Parcel Size"
                                                                  : "My Parcel Size",
                                                              style: TextStyle(
                                                                  color: Color(
                                                                      0xff131415),
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  fontSize:
                                                                      ScreenUtil()
                                                                          .setSp(
                                                                              16)),
                                                            )
                                                          ],
                                                        ),
                                                        Visibility(
                                                          child: Text(
                                                            manualParameters !=
                                                                    null
                                                                ? "${manualParameters?.length} x ${manualParameters?.width} x ${manualParameters?.height}cm, ${manualParameters?.weight}KG"
                                                                : "",
                                                            textAlign: TextAlign
                                                                .center,
                                                            style: TextStyle(
                                                                color: Color(
                                                                    0xff6C757D),
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                fontSize:
                                                                    ScreenUtil()
                                                                        .setSp(
                                                                            12)),
                                                            maxLines: 1,
                                                          ),
                                                          visible:
                                                              manualParameters !=
                                                                  null,
                                                        ),
                                                      ],
                                                    ),
                                                    onTap: () {
                                                      goToManualSizeBox(
                                                          context,
                                                          manualParameters !=
                                                                  null
                                                              ? manualParameters!
                                                              : OfferBoxItem(
                                                                  width: "15",
                                                                  height: "9",
                                                                  length: "20",
                                                                  weight: "1"));
                                                    },
                                                  )
                                                ],
                                              )
                                            ],
                                          ),
                                          SizedBox(
                                            height: ScreenUtil().setHeight(4),
                                          ),
                                          getListBoxItem()
                                        ],
                                      ),
                                      visible: mEditOffer.isPickup == 0,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(24),
                                    ),
                                    Text(
                                      'Offer  period',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderDateRangePicker(
                                      name: 'date_range',
                                      style: textRegisterStyle,
                                      firstDate: DateTime.now(),
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(context),
                                      ]),
                                      lastDate: DateTime(
                                          DateTime.now().year + 1,
                                          DateTime.now().month,
                                          DateTime.now().day),
                                      format: DateFormat('MMM dd, yyyy'),
                                      onChanged: (value) {
                                        if(value!=null){
                                          mEditOffer.startTime = getDate(value.start);
                                          mEditOffer.endTime = getDate(value.end);
                                        }
                                      },
                                      decoration: _getInputDecoration(
                                          "Start date - End date",
                                          isDate: true),
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(24),
                                    ),
                                    Text(
                                      'Date of Shipment',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderDateTimePicker(
                                        name: "shippingDate",
                                        inputType: InputType.date,
                                        resetIcon: Icon(null),
                                        decoration: _getInputDecoration(
                                            "Shipping Date",
                                            isDate: true),
                                        firstDate: DateTime.now(),
                                      validator: FormBuilderValidators.compose([
                                          FormBuilderValidators.required(context),
                                        ]),
                                        lastDate: DateTime(
                                            DateTime.now().year + 1,
                                            DateTime.now().month,
                                            DateTime.now().day),
                                        format: DateFormat('MMM dd, yyyy'),
                                        onChanged: (value) {
                                          if (value is DateTime) {
                                            mEditOffer.shippingDate =
                                                getDate(value);
                                          }
                                        },
                                        valueTransformer: (value) {
                                          if (value != null) {
                                            return getDate((value));
                                          }
                                          return value;
                                        }),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(24),
                                    ),
                                    Row(
                                      children: [
                                        Text(
                                          "Invoice Value of Donation:",
                                          style: TextStyle(
                                              color: Color(0xff131415),
                                              fontSize: ScreenUtil().setSp(14),
                                              fontWeight: FontWeight.w700),
                                        ),
                                        Expanded(
                                            child: Text(
                                          "\$$totalCost",
                                          style: TextStyle(
                                              color: Color(0xff131415),
                                              fontSize: ScreenUtil().setSp(14),
                                              fontWeight: FontWeight.w700),
                                          textAlign: TextAlign.end,
                                        ))
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        controller: scrollController,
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
                            onPressed: isEnabled ? () => nextFunction() : null,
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

  InputDecoration _getInputDecoration(String hintText,
      {int padding = 0,
      bool isPrice = false,
      bool isDate = false,
      bool isEnabled = true}) {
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
      filled: true,
      fillColor: (!isEnabled) ? Color(0xffE8EEF4) : Colors.white,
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
      prefixText: isPrice ? '\$' : '',
      prefixStyle: TextStyle(
          color: Color(0xff131415),
          fontSize: ScreenUtil().setSp(16),
          fontWeight: FontWeight.w300,
          fontFamily: 'Nunito'),
      suffix: isDate
          ? SvgPicture.asset(
              'assets/icon_date_range.svg',
              fit: BoxFit.contain,
              height: ScreenUtil().setWidth(18),
              width: ScreenUtil().setWidth(18),
            )
          : null,
    );
  }

  String getDate(DateTime dateTime) {
    var val = DateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS").format(dateTime);
// There is no timezone data associated with DateTime, so you have to use the following code to get the timezone info
    var offset = dateTime.timeZoneOffset;
    var hours = offset.inHours > 0
        ? offset.inHours
        : 1; // For fixing divide by zero error
    if (!offset.isNegative) {
      val = val +
          "+" +
          offset.inHours.toString().padLeft(2, '0') +
          ":" +
          (offset.inMinutes % (hours * 60)).toString().padLeft(2, '0');
    } else {
      val = val +
          offset.inHours.toString().padLeft(2, '0') +
          ":" +
          (offset.inMinutes % (hours * 60)).toString().padLeft(2, '0');
    }
    return val;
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

  Widget getListBoxItem() {
    return Container(
      alignment: Alignment.center,
      child: GridView.builder(
        itemCount: _offerBoxItems.length,
        controller: scrollController,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          // crossAxisSpacing: ScreenUtil().setWidth(16),
          childAspectRatio: 1,
          //mainAxisSpacing: ScreenUtil().setWidth(16),
        ),
        itemBuilder: (BuildContext context, int index) {
          return _buildBoxItem(index);
        },
        shrinkWrap: true,
      ),
    );
  }

  Widget _buildBoxItem(
    int index,
  ) {
    OfferBoxItem boxItem = _offerBoxItems[index];
    return GestureDetector(
      child: Container(
        padding: EdgeInsets.all(ScreenUtil().setWidth(4)),
        alignment: Alignment.center,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "${boxItem.name}",
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: (boxItem.isSelect!) ? Colors.white : Color(0xff333333),
                  fontWeight: FontWeight.w700,
                  fontSize: ScreenUtil().setSp(14)),
              maxLines: 2,
            ),
            SizedBox(
              height: ScreenUtil().setHeight(5),
            ),
            Text(
              "${boxItem.subName}",
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: (boxItem.isSelect!)
                      ? Color(0xffA7DBFF)
                      : Color(0xff6C757D),
                  fontWeight: FontWeight.w700,
                  fontSize: ScreenUtil().setSp(12)),
              maxLines: 1,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  fit: FlexFit.tight,
                  child: Text(
                    "${boxItem.length} x ${boxItem.width} x ${boxItem.height}cm",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: (boxItem.isSelect!)
                            ? Color(0xffA7DBFF)
                            : Color(0xff6C757D),
                        fontWeight: FontWeight.w700,
                        fontSize: ScreenUtil().setSp(12)),
                    maxLines: 1,
                  ),
                )
              ],
            )
          ],
        ),
        decoration: BoxDecoration(
          color: boxItem.isSelect! ? Color(0xff215274) : Color(0xffffffff),
          border: Border.all(
              color: boxItem.isSelect! ? Color(0xff215274) : Color(0xffBFCFCE),
              width: ScreenUtil().setWidth(1)),
        ),
      ),
      onTap: () {
        if (!boxItem.isSelect!) {
          setState(() {
            _offerBoxItems.forEach((element) {
              if (element.id == boxItem.id) {
                element.isSelect = true;
              } else {
                element.isSelect = false;
              }
            });
          });
          boxItem.postcode = mEditOffer.postcode;
          boxItem.requestId = mEditOffer.requestId;
          manualParameters = null;
          bloc!.getDeliveryPrice(boxItem);
        }
      },
    );
  }
}
