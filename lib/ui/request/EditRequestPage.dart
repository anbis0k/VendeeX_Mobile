import 'dart:io';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/ui/request/EditRequestTwoPage.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';

import 'edit_request_bloc.dart';

class EditRequestPage extends StatefulWidget {
  const EditRequestPage(
      {Key? key,

      /// If set, enable the FusedLocationProvider on Android

      required this.editRequest})
      : super(key: key);

  final EditRequest editRequest;

  @override
  _EditRequestState createState() => _EditRequestState(editRequest);
}

class _EditRequestState extends WidgetSate<EditRequestPage, EditRequestBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();
  final TextEditingController _controllerCategory = TextEditingController();
  bool isEnabled = false;
  List<dynamic> images = [];
  late CategoryStorage categoryStorage;
  List<CommunityShot> activeCommunities = [];
  List<CategoryStorage> categories = [];
  List<CategoryStorage> subCategories = [];
  late EditRequest editRequest;

  _EditRequestState(this.editRequest);

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if (data is EditRequestSuccess) {
//        if (images.isNotEmpty) {
//          bloc.uploadImages(images, data.requestItem.id);
//        } else {
//          Navigator.of(context).pop({'isUpdate': true});
//        }
        Navigator.of(context).pop({'isUpdate': true});
      } else if (data is Success) {
        Navigator.of(context).pop({'isUpdate': true});
      } else if (data is CommunityShotList) {
        activeCommunities = data.list;
        if (widget.editRequest.communityId!.isNotEmpty) {
          _fbKey.currentState!.fields["communityId"]!
              .didChange(widget.editRequest.communityId);
        }
      } else if (data is CategoryFromId) {
        categoryStorage = data.categoryStorage!;
        setState(() {
          _controllerCategory.text = categoryStorage.name!;
        });
      } else if (data is CategoryList) {
        setState(() {
          categories = data.list.cast<CategoryStorage>();
          _onSelectedCategory(editRequest.categoryId!);
        });
      } else if (data is SubCategoryList) {
        setState(() {
          if (data.firstId == editRequest.subCategoryId) {
            _fbKey.currentState!.fields["subCategoryId"]!
                .didChange(editRequest.subCategoryId);
          }
          subCategories = data.list.cast<CategoryStorage>();
        });
      }
    });
    bloc!.getCommunity();
    bloc!.getCategories();
    super.initState();
  }

  void _onSelectedCategory(String categoryId) async {
    _fbKey.currentState!.fields["subCategoryId"]!.reset();
    bloc!.getSubCategories(categoryId);
  }

  nextFunction(Map<String, dynamic> json) {
    print("Value - $json");
    if (_fbKey.currentState!.saveAndValidate()) {
      editRequest.categoryId = json["categoryId"];
      editRequest.subCategoryId = json["subCategoryId"];
      editRequest.communityId =
          json["communityId"] != null ? json["communityId"] : "";
      editRequest.title = json["title"];
      editRequest.description = json["description"];
      editRequest.actionType = json["actionType"];
      openStepTwo(editRequest);
    }
  }

  openStepTwo(EditRequest editRequest) async {
    final results = await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => ThemeConsumer(
                    child: EditRequestTwoPage(
                  editRequest: editRequest,
                ))));

    if (results != null && results.containsKey('editRequest')) {
      setState(() {
        editRequest = results['editRequest'];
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
                      child: Row(
                        children: [
                          Expanded(
                              child: Text(
                            "Edit request",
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
                                autovalidateMode:
                                    AutovalidateMode.onUserInteraction,
                                initialValue: {
                                  if (editRequest.communityId != null)
                                    "communityId": editRequest.communityId,
                                  if (editRequest.title!.isNotEmpty)
                                    "title": editRequest.title,
                                  if (editRequest.description!.isNotEmpty)
                                    "description": editRequest.description,
                                  "actionType": editRequest.actionType,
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
                                    Text(
                                      'Category',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderDropdown<String>(
                                      name: "categoryId",
                                      style: fieldStyle,
                                      initialValue: editRequest.categoryId,
                                      valueTransformer: (value) {
                                        if (value != null)
                                          return value.toString();
                                        return "";
                                      },
                                      decoration: _getInputDecoration(
                                          "Select Category"),
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(context)
                                      ]),
                                      onChanged: (newValue) {
                                        if (newValue != null) {
                                          _onSelectedCategory(
                                              newValue as String);
                                        }
                                      },
                                      items: categories.isNotEmpty
                                          ? categories.map((category) {
                                              return DropdownMenuItem(
                                                  value: category.id,
                                                  child:
                                                      Text('${category.name}'));
                                            }).toList()
                                          : [],
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(24),
                                    ),
                                    Text(
                                      'Subcategory',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderDropdown<String>(
                                      name: "subCategoryId",
                                      style: fieldStyle,
                                      valueTransformer: (value) {
                                        if (value != null)
                                          return value.toString();
                                        return "";
                                      },
                                      decoration: _getInputDecoration(
                                          "Select Subcategory"),
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(context)
                                      ]),
                                      items: subCategories.isNotEmpty
                                          ? subCategories.map((category) {
                                              return DropdownMenuItem(
                                                  value: category.id,
                                                  child:
                                                      Text('${category.name}'));
                                            }).toList()
                                          : [],
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(24),
                                    ),
                                    Text(
                                      'Community',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderDropdown<String>(
                                      name: "communityId",
                                      style: textRegisterStyle,
                                      valueTransformer: (value) {
                                        if (value != null)
                                          return value.toString();
                                        return "";
                                      },
                                      allowClear: true,
                                      decoration:
                                          _getInputDecoration("Community"),
                                      items: activeCommunities.isNotEmpty
                                          ? activeCommunities.map((community) {
                                              return DropdownMenuItem(
                                                  value: community.id,
                                                  child: Text(
                                                      '${community.name}'));
                                            }).toList()
                                          : [],
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(24),
                                    ),

                                    Text(
                                      'Title/Heading',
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
                                      decoration: _getInputDecoration(
                                          "Title of Request"),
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
                                      'Description of item',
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
                                    Text(
                                      'I want to:',
                                      style: titleStyle,
                                    ),
                                    SizedBox(
                                      height: ScreenUtil().setHeight(4),
                                    ),
                                    FormBuilderRadioGroup(
                                      decoration: _getInputDecoration(''),
                                      activeColor: primary,
                                      orientation: OptionsOrientation.vertical,
                                      name: 'actionType',
                                      validator: FormBuilderValidators.compose([
                                        FormBuilderValidators.required(context)
                                      ]),
                                      options: actionTypeOptions
                                          .map((actionType) =>
                                              FormBuilderFieldOption(
                                                value: actionType.id,
                                                child: Text(
                                                  '${actionType.name}',
                                                  style: fieldStyle,
                                                ),
                                              ))
                                          .toList(growable: false),
                                    ),

                                    // FormBuilderImagePicker(
                                    //   attribute: 'images',
                                    //   maxHeight: 600,
                                    //   maxWidth: 600,
                                    //   imageQuality: 80,
                                    //   imageMargin: EdgeInsets.all(
                                    //       ScreenUtil().setWidth(8)),
                                    //   decoration: const InputDecoration(
                                    //     labelText: 'Images',
                                    //   ),
                                    //   maxImages: 5,
                                    //   iconColor: secondPrimary,
                                    //   // readOnly: true,
                                    //   validators: [],
                                    // ),
                                    // SizedBox(height: 15),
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
