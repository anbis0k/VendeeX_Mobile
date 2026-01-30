import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';

import 'package:sprintf/sprintf.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/ui/GooglePlacePage.dart';
import 'package:vendeex_mobile_app/ui/request/AddRequestThreePage.dart';
import 'package:vendeex_mobile_app/ui/request/SelectCategoryPage.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';
import 'package:vendeex_mobile_app/ui/request/add_request_bloc.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';

class AddRequestTwoPage extends StatefulWidget {
  const AddRequestTwoPage({
    Key? key,

    /// If set, enable the FusedLocationProvider on Android

    required this.createRequest,
  }) : super(key: key);

  final CreateRequest createRequest;

  @override
  _AddRequestStepTwoState createState() =>
      _AddRequestStepTwoState(createRequest);
}

class _AddRequestStepTwoState
    extends WidgetSate<AddRequestTwoPage, AddRequestBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();
  late UserProfile mUserProfile;
  bool isEnabled = false;
  late CreateRequest createRequest;
  late CategoryStorage categoryStorage;
  List<CommunityShot> activeCommunities = [];
  final TextEditingController _controllerLocation = TextEditingController();
  final TextEditingController _controllerPostalCode = TextEditingController();
  double lat = 0.0;
  double lng = 0.0;
  String location = "";
  bool isCharitable = false;

  _AddRequestStepTwoState(this.createRequest);

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if (data is Success) {
        Navigator.of(context).pop({'isUpdate': true});
      }
      if (data is Profile) {
        mUserProfile = data.userProfile;

        setState(() {
          _controllerPostalCode.text = mUserProfile.postalcode!;
        });
      }
    });
    if (createRequest.location != null) {
      lat = createRequest.lat!;
      lng = createRequest.lng!;
      location = createRequest.location!;
      _controllerLocation.text = location;
      enableButton();
    }
    if (createRequest.actionType == 2 && createRequest.isCharitable != null) {
      isCharitable = createRequest.isCharitable!;
    }

    bloc!.getProfile();
    super.initState();
  }

  selectCategory(BuildContext context) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(child: SelectCategoryPage())),
    );
    if (results != null && results.containsKey('idCategory')) {
      String id = results['idCategory'];
      bloc!.getCategoriesFromId(id);
    }
  }

  openStepThree(CreateRequest request) async {
    final results = await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => ThemeConsumer(
                    child: AddRequestThreePage(
                  createRequest: createRequest,
                ))));

    if (results != null && results.containsKey('createRequest')) {
      setState(() {
        createRequest = results['createRequest'];
      });
    }
  }

  getCreateRequestData(Map<String, dynamic> json) {
    createRequest.brand = json["brand"] != null ? json["brand"] : "";
    createRequest.isNew = json["isNew"];
    createRequest.postalcode = json["postalcode"];
    createRequest.lat = lat;
    createRequest.lng = lng;
    createRequest.location = location;
    if (createRequest.actionType != 2) {
      createRequest.priceMin = json["priceMin"] != null
          ? ((json["priceMin"] is String)
              ? num.parse(json["priceMin"])
              : json["priceMin"])
          : 0;
      createRequest.priceMax = json["priceMax"] != null
          ? ((json["priceMax"] is String)
              ? num.parse(json["priceMax"])
              : json["priceMax"])
          : 0;
    }
    createRequest.listingType = json["listingType"];
    if (json["date_range"] != null && (json["date_range"] is DateTimeRange)) {
      DateTimeRange dateTimeRange = json["date_range"] as DateTimeRange;
      createRequest.startTime = getDate(dateTimeRange.start);
      createRequest.endTime = getDate(dateTimeRange.end);
    }
    if (isCharitable) {
      createRequest.isCharitable = isCharitable;
      createRequest.charitableName =
          json["charitableName"] != null ? json["charitableName"] : "";
      createRequest.charitableCode =
          json["charitableCode"] != null ? json["charitableCode"] : "";
    }
  }

  nextFunction(Map<String, dynamic> json) {
    print("Value - $json");
    if (_fbKey.currentState!.saveAndValidate()) {
      //images = json["images"];
      createRequest.brand = json["brand"] != null ? json["brand"] : "";
      createRequest.isNew = json["isNew"];
      createRequest.itemCount = json["itemCount"].toString();
      createRequest.lat = lat;
      createRequest.lng = lng;
      createRequest.location = location;
      createRequest.priceMin = json["priceMin"] != null
          ? ((json["priceMin"] is String)
              ? num.parse(json["priceMin"])
              : json["priceMin"])
          : 0;
      createRequest.priceMax = json["priceMax"] != null
          ? ((json["priceMax"] is String)
              ? num.parse(json["priceMax"])
              : json["priceMax"])
          : 0;
      createRequest.listingType = json["listingType"];
      createRequest.postalcode = json["postalcode"];
      if (json["date_range"] != null && (json["date_range"] is DateTimeRange)) {
        DateTimeRange dateTimeRange = json["date_range"] as DateTimeRange;
        createRequest.startTime = getDate(dateTimeRange.start);
        createRequest.endTime = getDate(dateTimeRange.end);
      }
      if (isCharitable) {
        createRequest.isCharitable = isCharitable;
        createRequest.charitableName =
            json["charitableName"] != null ? json["charitableName"] : "";
        createRequest.charitableCode =
            json["charitableCode"] != null ? json["charitableCode"] : "";
      }
      openStepThree(createRequest);
      // bloc.create(createRequest);
    }
  }

  goBack(BuildContext context) {
    getCreateRequestData(_fbKey.currentState!.value);
    Navigator.of(context).pop({'createRequest': createRequest});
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

  goToGooglePlace(BuildContext context) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(child: GooglePlacePage())),
    );
    if (results != null) {
      if (results.containsKey('lat')) {
        lat = results['lat'];
      }
      if (results.containsKey('lng')) {
        lng = results['lng'];
      }
      if (results.containsKey('location')) {
        setState(() {
          location = results['location'];
          _controllerLocation.text = location;
        });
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
                      child: Row(
                        children: [
                          Expanded(
                              child: Text(
                            "Complete Request Info",
                            style: TextStyle(
                                color: colorText,
                                fontSize: ScreenUtil().setSp(34),
                                fontWeight: FontWeight.w700),
                          ))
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
                                autovalidateMode: AutovalidateMode.always,
                                initialValue: {
                                  "communityId": createRequest.communityId,
                                  if (createRequest.brand != null)
                                    "brand": createRequest.brand,
                                  if (createRequest.priceMin != null)
                                    "priceMin":
                                        createRequest.priceMin.toString(),
                                  if (createRequest.priceMax != null)
                                    "priceMax":
                                        createRequest.priceMax.toString(),
                                  if (createRequest.itemCount != null)
                                    "itemCount":
                                        createRequest.itemCount.toString(),
                                  "date_range": DateTimeRange(
                                      start: (createRequest.startTime == null ||
                                              (createRequest.startTime != null &&
                                                  DateTime.now().isAfter(
                                                      DateTime.parse(
                                                          createRequest
                                                              .startTime!))))
                                          ? DateTime.now()
                                              .add(Duration(hours: 1))
                                          : createRequest.startTime != null
                                              ? DateTime.parse(
                                                  createRequest.startTime!)
                                              : DateTime.now()
                                                  .add(Duration(hours: 1)),
                                      end: (createRequest.endTime == null ||
                                              (createRequest.endTime != null &&
                                                  DateTime.now().isAfter(
                                                      DateTime.parse(
                                                          createRequest.endTime!))))
                                          ? DateTime.now().add(Duration(days: 10))
                                          : createRequest.endTime != null
                                              ? DateTime.parse(createRequest.endTime!)
                                              : DateTime.now().add(Duration(days: 10))),
                                  "listingType":
                                      createRequest.listingType != null
                                          ? createRequest.listingType
                                          : 0,
                                  "isNew": createRequest.isNew != null
                                      ? createRequest.isNew
                                      : 0,
                                  if (createRequest.actionType == 2) ...{
                                    if (createRequest.charitableName !=
                                        null) ...{
                                      "charitableName":
                                          createRequest.charitableName
                                    },
                                    if (createRequest.charitableCode !=
                                        null) ...{
                                      "charitableCode":
                                          createRequest.charitableCode
                                    }
                                  }
                                },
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
                                    if (createRequest.actionType == 2587)
                                      Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                  child: Text(
                                                'I Belong to Registered Charity',
                                                style: TextStyle(
                                                    color: Color(0xff131415),
                                                    fontSize:
                                                        ScreenUtil().setSp(17),
                                                    fontWeight: FontWeight.w300,
                                                    fontFamily: 'Nunito'),
                                              )),
                                              GFToggle(
                                                onChanged: (val) {
                                                  setState(() {
                                                    isCharitable = val!;
                                                  });
                                                },
                                                enabledTrackColor:
                                                    Color(0xff2A6E91),
                                                value: isCharitable,
                                                type: GFToggleType.ios,
                                              ),
                                            ],
                                          ),
                                          SizedBox(
                                            height: ScreenUtil().setHeight(8),
                                          ),
                                          Visibility(
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Registered Charity Name',
                                                  style: titleStyle,
                                                ),
                                                SizedBox(
                                                  height:
                                                      ScreenUtil().setHeight(4),
                                                ),
                                                FormBuilderTextField(
                                                  name: "charitableName",
                                                  style: textRegisterStyle,
                                                  textCapitalization:
                                                      TextCapitalization
                                                          .sentences,
                                                  decoration:
                                                      _getInputDecoration(
                                                          "Name of the charity"),
                                                  maxLength: 80,
                                                  validator:
                                                      FormBuilderValidators
                                                          .compose([
                                                    FormBuilderValidators
                                                        .maxLength(
                                                      context,
                                                      80,
                                                    ),
                                                  ]),
                                                  keyboardType:
                                                      TextInputType.text,
                                                ),
                                                SizedBox(
                                                  height:
                                                      ScreenUtil().setHeight(8),
                                                ),
                                                Text(
                                                  'Registration Number',
                                                  style: titleStyle,
                                                ),
                                                SizedBox(
                                                  height:
                                                      ScreenUtil().setHeight(4),
                                                ),
                                                FormBuilderTextField(
                                                  name: "charitableCode",
                                                  style: textRegisterStyle,
                                                  textCapitalization:
                                                      TextCapitalization
                                                          .sentences,
                                                  decoration: _getInputDecoration(
                                                      "Registration number of the charity"),
                                                  maxLength: 80,
                                                  validator:
                                                      FormBuilderValidators
                                                          .compose([
                                                    FormBuilderValidators
                                                        .maxLength(
                                                      context,
                                                      80,
                                                    ),
                                                  ]),
                                                  keyboardType:
                                                      TextInputType.text,
                                                ),
                                                SizedBox(
                                                  height:
                                                      ScreenUtil().setHeight(8),
                                                ),
                                              ],
                                            ),
                                            visible: isCharitable,
                                          )
                                        ],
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
                                      decoration: _getInputDecoration("Brand"),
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
                                      height: ScreenUtil().setHeight(8),
                                    ),
                                    Text(
                                      'Condition',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderRadioGroup(
                                      decoration: _getInputDecoration(''),
                                      activeColor: primary,
                                      orientation: OptionsOrientation.vertical,
                                      name: 'isNew',
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(context)
                                      ]),
                                      options: conditionOptions
                                          .map((conditionType) =>
                                              FormBuilderFieldOption(
                                                value: conditionType.id,
                                                child: Text(
                                                  '${conditionType.name}',
                                                  style: fieldStyle,
                                                ),
                                              ))
                                          .toList(growable: false),
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(24),
                                    ),
                                    Text(
                                      'Delivery address',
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
                                    Text(
                                      "ZIP / Postal Code",
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderTextField(
                                      name: "postalcode",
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
                                    Text(
                                      'I have prepared to pay for this item:',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    createRequest.actionType != 2
                                        ? Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                child: FormBuilderTextField(
                                                  name: "priceMin",
                                                  style: fieldStyle,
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
                                                  validator:
                                                      FormBuilderValidators
                                                          .compose([
                                                    FormBuilderValidators
                                                        .numeric(context),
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
                                                ),
                                              ),
                                              SizedBox(
                                                width:
                                                    ScreenUtil().setWidth(16),
                                              ),
                                              Text(
                                                'to',
                                                style: titleStyle,
                                              ),
                                              SizedBox(
                                                width:
                                                    ScreenUtil().setWidth(16),
                                              ),
                                              Expanded(
                                                child: FormBuilderTextField(
                                                  name: "priceMax",
                                                  style: fieldStyle,
                                                  decoration:
                                                      _getInputDecoration("100",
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
                                                  validator:
                                                      FormBuilderValidators
                                                          .compose([
                                                    FormBuilderValidators
                                                        .numeric(context),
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
                                                ),
                                              ),
                                            ],
                                          )
                                        : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                child: FormBuilderTextField(
                                                  name: "price",
                                                  style: fieldStyle,
                                                  readOnly: true,
                                                  decoration:
                                                      _getInputDecoration("0",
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
                                                  validator:
                                                      FormBuilderValidators
                                                          .compose([
                                                    FormBuilderValidators
                                                        .numeric(context),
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
                                                ),
                                              ),
                                              SizedBox(
                                                width:
                                                    ScreenUtil().setWidth(32),
                                              ),
                                              Expanded(
                                                child: Container(),
                                              ),
                                            ],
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
                                    SizedBox(
                                      height: ScreenUtil().setHeight(24),
                                    ),
                                    Text(
                                      'Listing Type:',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderRadioGroup(
                                      decoration: _getInputDecoration(''),
                                      activeColor: primary,
                                      orientation: OptionsOrientation.vertical,
                                      name: 'listingType',
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(context)
                                      ]),
                                      options: listingTypeOptions
                                          .map((listingType) =>
                                              FormBuilderFieldOption(
                                                value: listingType.id,
                                                child: Text(
                                                  '${listingType.name}',
                                                  style: fieldStyle,
                                                ),
                                              ))
                                          .toList(growable: false),
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(24),
                                    ),
                                    Text(
                                      'I’d like to receive your offers during:',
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
                                      // valueTransformer: (DateTimeRange? value) {
                                      //   if (value != null) {
                                      //     return (value.start!=null&&value.end!=null)
                                      //         ? [
                                      //             getDate((value as List)[0]),
                                      //             getDate((value as List)[1])
                                      //           ]
                                      //         : [
                                      //             getDate((value as List)[0]),
                                      //             getDate((value as List)[0])
                                      //           ];
                                      //   }
                                      //
                                      //   return value;
                                      // },
                                      decoration: _getInputDecoration(
                                          "Start date - End date",
                                          isDate: true),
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

  InputDecoration _getInputDecoration(String hintText,
      {int padding = 0, bool isPrice = false, bool isDate = false}) {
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
      fillColor: (isPrice && createRequest.actionType == 2)
          ? Color(0xffE8EEF4)
          : Colors.white,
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
        message != null ? message : "",
        style: TextStyle(
          fontSize: 20,
        ),
        textAlign: TextAlign.center,
      ),
    ));
  }
}
