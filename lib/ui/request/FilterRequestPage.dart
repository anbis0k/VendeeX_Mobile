import 'dart:convert';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_tags/flutter_tags.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/category.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/ui/GooglePlacePage.dart';
import 'package:vendeex_mobile_app/ui/request/EditRequestPage.dart';
import 'package:vendeex_mobile_app/ui/request/ListChooseCategoriesNewPage.dart';
import 'package:vendeex_mobile_app/ui/request/my_request_bloc.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/custom_widget.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';

class FilterRequestPage extends StatefulWidget {
  @override
  _FilterRequestState createState() => _FilterRequestState();
}

class _FilterRequestState extends WidgetSate<FilterRequestPage, MyRequestBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();
  RequestSearchModel requestSearchModel = RequestSearchModel();
  final _scrollController = ScrollController();
  List<RequestItem> requestList = [];
  late UserProfile userProfile;
  late int totalItems;
  final TextEditingController _controllerLocation = TextEditingController();
  final TextEditingController _controllerCoordinates = TextEditingController();
  List<CategoryStorage> categories = [];
  List<CategoryStorage> selectCategories = [];

  goToGooglePlace(BuildContext context) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(child: GooglePlacePage())),
    );
    if (results != null) {
      if (results.containsKey('lat') && results.containsKey('lng')) {
        requestSearchModel.coordinates = "${results['lng']},${results['lat']}";
        requestSearchModel.page = 1;
        bloc!.getFiltersListPage(requestSearchModel);
      }

      if (results.containsKey('location')) {
        setState(() {
          _controllerLocation.text = results['location'];
        });
      }
    }
  }

  goToCategories(BuildContext context) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: ListChooseCategoriesNewPage(
                categories: categories,
              ))),
    );
    if (results != null) {
      if (results.containsKey('selectCategories')) {
        //  bloc.getSubCategories(results["selectCategories"]);
        setState(() {
          selectCategories = results["selectCategories"];
        });
        String c = "";
        selectCategories.forEach((element) {
          c = c.isNotEmpty ? "$c,${element.id}" : "${element.id}";
        });
        requestSearchModel.categories = c;
        requestSearchModel.page = 1;
        bloc!.getFiltersListPage(requestSearchModel);
      }
    }
  }

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if (data is AllRequestList) {
        setState(() {
          if (requestSearchModel.page == 1) {
            requestList = data.publicRequestResponse.dataList!;
          } else {
            requestList.addAll(data.publicRequestResponse.dataList!);
          }
          requestSearchModel.page=requestSearchModel.page!+1;
          totalItems = data.publicRequestResponse.totalItems!;
        });
      } else if (data is Success) {
        requestSearchModel.page = 1;
        bloc!.getFiltersListPage(requestSearchModel);
      } else if (data is Profile) {
        setState(() {
          userProfile = data.userProfile;
        });
      } else if (data is CategoryList) {
        categories = data.list.cast<CategoryStorage>();
      } else if (data is SubCategoryList) {
        selectCategories = data.list.cast<CategoryStorage>();
        String c = "";
        selectCategories.forEach((element) {
          c = c.isNotEmpty ? "$c,${element.id}" : "${element.id}";
        });
        requestSearchModel.categories = c;
        requestSearchModel.page = 1;
        bloc!.getFiltersListPage(requestSearchModel);
      }
    });
    bloc!.getCategories();
    requestSearchModel.page = 1;
    bloc!.getProfile();
    bloc!.getFiltersListPage(requestSearchModel);
    super.initState();
  }

  deleteFunction(String idRequest) {
    bloc!.deleteRequest(idRequest);
  }

  @override
  Widget build(BuildContext context) {
    TextStyle fieldStyle = TextStyle(
        color: Color(0xff131415),
        fontSize: ScreenUtil().setSp(16),
        fontFamily: 'Nunito');
    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        elevation: 2.0,
        backgroundColor: Colors.white,
        title: SvgPicture.asset(
          "assets/logo_VendeeX.svg",
          height: ScreenUtil().setWidth(32),
          fit: BoxFit.fitHeight,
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
                  children: [
                    FormBuilder(
                        key: _fbKey,
                        autovalidateMode: AutovalidateMode.disabled,
                        child: Column(
                          children: [
                            FormBuilderTextField(
                              name: "search",
                              style: fieldStyle,
                              textInputAction: TextInputAction.search,
                              onSubmitted:(value) {
                                requestSearchModel.page = 1;
                                requestSearchModel.search = value.toString();
                                bloc!.getFiltersListPage(requestSearchModel);
                              } ,
                              maxLines: 1,
                              textCapitalization: TextCapitalization.words,
                              decoration:
                                  _getInputDecorationSearch('I can provide...'),
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(30),
                              ],
                              keyboardType: TextInputType.text,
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
                              decoration: _getInputDecorationLocation(
                                  'In (Enter Location/Suburb)',
                                  "assets/icon_location.svg"),
                              validator: FormBuilderValidators.compose([
                                FormBuilderValidators.required(context,
                                    errorText:
                                        S.of(context).fieldCannotBeEmpty),
                              ]),
                              keyboardType: TextInputType.text,
                            ),
                            SizedBox(
                              height: ScreenUtil().setHeight(8),
                            ),
                            FormBuilderTextField(
                              name: "categories",
                              controller: _controllerCoordinates,
                              onTap: () {
                                FocusScope.of(context)
                                    .requestFocus(new FocusNode());
                                goToCategories(context);
                              },
                              style: fieldStyle,
                              readOnly: true,
                              showCursor: false,
                              maxLines: 1,
                              decoration: _getInputDecorationLocation(
                                  'By Categories (Select one or more)',
                                  "assets/icon_filters.svg"),
                              validator: FormBuilderValidators.compose([
                                FormBuilderValidators.required(context,
                                    errorText:
                                        S.of(context).fieldCannotBeEmpty),
                              ]),
                              keyboardType: TextInputType.text,
                            ),

                                    selectCategories.isNotEmpty
                                ? tags()
                                : Container()
                          ],
                        )),
                    Expanded(
                      child: RefreshIndicator(
                        child: requestList.isEmpty
                            ? emptyList()
                            : NotificationListener<ScrollNotification>(
                                onNotification: _handleScrollNotification,
                                child: ListView.builder(
                                  itemCount: calculateListItemCount(
                                      requestList, snapshot),
                                  controller: _scrollController,
                                  padding: EdgeInsets.only(
                                      top: ScreenUtil().setHeight(4)),
                                  shrinkWrap: true,
                                  itemBuilder: (context, index) {
                                    return index >= requestList.length
                                        ? _buildLoaderListItem()
                                        : _buildDataListItem(
                                            requestList[index]);
                                  },
                                ),
                              ),
                        onRefresh: _refreshList,
                      ),
                    )
                  ],
                ),
                inAsyncCall: ((!snapshot.hasData) ||
                    snapshot.hasData && snapshot.data is Loading));
          }),
    );
  }

  Future<void> _refreshList() async {
    requestSearchModel.page = 1;
    bloc!.getFiltersListPage(requestSearchModel);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollEndNotification &&
        _scrollController.position.extentAfter == 0) {
      if (requestList.length < totalItems)
        bloc!.getFiltersListPage(requestSearchModel);
    }

    return false;
  }

  int calculateListItemCount(
      List<RequestItem> requestList, AsyncSnapshot<AppState> snapshot) {
    if (!(snapshot.data is Loading)) {
      return requestList.length;
    } else {
      // + 1 for the loading indicator
      return requestList.length + 1;
    }
  }

  Widget _buildLoaderListItem() {
    return Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildDataListItem(RequestItem requestItem) {
    TextStyle titleStyle = TextStyle(
        color: Color(0xff131415),
        fontSize: ScreenUtil().setSp(15),
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w700);
    TextStyle descriptionsStyle = TextStyle(
        color: Color(0xff6C757D),
        fontSize: ScreenUtil().setSp(12),
        fontWeight: FontWeight.normal,
        fontFamily: 'Nunito');
    return InkWell(
      child: Container(
        height: ScreenUtil().setWidth(184),
        margin: EdgeInsets.only(
            top: ScreenUtil().setHeight(8),
            bottom: ScreenUtil().setHeight(8),
            left: ScreenUtil().setWidth(16),
            right: ScreenUtil().setWidth(16)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            getViewRequest(requestItem),
            Divider(
              thickness: ScreenUtil().setWidth(1),
              height: ScreenUtil().setWidth(1),
              color: Color(0xffE8EEF4),
            ),
            Expanded(
              child: Container(
                alignment: Alignment.center,
                child: Text(
                  userProfile.id! == requestItem.userId
                      ? "You received ${requestItem.countOffers} " +
                          ((requestItem.offerCount! > 1) ? "offers" : "offer")
                      : 'You made ${requestItem.countOffers} ' +
                          ((requestItem.countOffers! > 1) ? "offers" : "offer"),
                  style: TextStyle(
                      color: Color(0xff2A6E91),
                      fontSize: ScreenUtil().setSp(12)),
                ),
              ),
            )
          ],
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.all(Radius.circular(ScreenUtil().setWidth(2))),
          boxShadow: [
            BoxShadow(
              color: Color(0xffE8EEF4),
              offset: Offset(0, 2),
              blurRadius: 2,
            ),
          ],
        ),
      ),
      onTap: () {
        goToDetailRequests(context, requestItem);
      },
    );
  }

  goToEditRequest(BuildContext context, RequestItem requestItem) async {
    EditRequest editRequest = EditRequest(
      id: requestItem.id,
      title: requestItem.title,
      actionType: requestItem.actionType,
      brand: requestItem.brand,
      categoryId: requestItem.categoryId,
      description: requestItem.description,
      endTime: requestItem.endTime,
      isNew: requestItem.isNew,
      //latitude: requestItem.latitude,
      listingType: requestItem.listingType,
      //  longitude: requestItem.longitude,
      // postcode: requestItem.location,
      // priceMax: requestItem.priceMax,
      // priceMin: requestItem.priceMin,
      startTime: requestItem.startTime,
      // images: requestItem.images
    );
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: EditRequestPage(
                editRequest: editRequest,
              ))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        requestSearchModel.page = 1;
        bloc!.getFiltersListPage(requestSearchModel);
      }
    }
  }

  Widget line(String title, String text) {
    TextStyle titleStyle = TextStyle(
        color: Color(0xff6C757D),
        fontSize: ScreenUtil().setSp(12),
        fontFamily: 'Nunito',
        fontWeight: FontWeight.normal);
    TextStyle textStyle = TextStyle(
        color: Color(0xff131415),
        fontSize: ScreenUtil().setSp(12),
        fontWeight: FontWeight.normal,
        fontFamily: 'Nunito');
    return Row(
      children: [
        Text(
          '$title: ',
          style: titleStyle,
        ),
        Expanded(
          child: Text(
            '$text',
            style: textStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        )
      ],
    );
  }

  void showDialogDeleteRequest(String id) {
    AwesomeDialog(
        context: context,
        dialogType: DialogType.WARNING,
        animType: AnimType.SCALE,
        btnOkText: "Delete",
        btnCancelText: "Cancel",
        title: "Warning",
        btnOkOnPress: () {
          deleteFunction(id);
        },
        btnCancelOnPress: () {},
        desc: "Are you sure you want to delete request?")
      ..show();
  }

  @override
  void dispose() {
    super.dispose();
  }

  bool toBoolean(String str, [bool? strict]) {
    if (strict == true) {
      return str == '1' || str == 'true';
    }
    return str != '0' && str != 'false' && str != '';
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

  InputDecoration _getInputDecorationSearch(String hintText) {
    return new InputDecoration(
      border: OutlineInputBorder(),
      filled: true,
      enabledBorder: OutlineInputBorder(
        borderSide:
            BorderSide(color: Colors.white, width: ScreenUtil().setWidth(1)),
        borderRadius: BorderRadius.circular(ScreenUtil().setWidth(2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide:
            BorderSide(color: Colors.white, width: ScreenUtil().setWidth(1)),
        borderRadius: BorderRadius.circular(ScreenUtil().setWidth(2)),
      ),
      contentPadding: EdgeInsets.only(
        right: ScreenUtil().setWidth(24.0),
        left: ScreenUtil().setWidth(24.0),
      ),
      fillColor: Colors.white,
      hintText: hintText,
      labelStyle: TextStyle(
          fontSize: ScreenUtil().setSp(16),
          color: Color(0xffBFCFCE),
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w300),
      hintStyle: TextStyle(
          fontSize: 16.0, color: Color(0xffBFCFCE), fontFamily: 'Nunito'),
    );
  }

  InputDecoration _getInputDecorationLocation(String hintText, String icon) {
    return new InputDecoration(
        border: OutlineInputBorder(),
        filled: true,
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
              color: Color(0xffE8EEF4), width: ScreenUtil().setWidth(1)),
          borderRadius: BorderRadius.circular(ScreenUtil().setWidth(0)),
        ),
        contentPadding: EdgeInsets.only(
          right: ScreenUtil().setWidth(24.0),
          left: ScreenUtil().setWidth(24.0),
        ),
        fillColor: Color(0xffFAFCFC),
        hintText: hintText,
        labelStyle: TextStyle(
            fontSize: ScreenUtil().setSp(16),
            color: Color(0xff131415),
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w300),
        hintStyle: TextStyle(
            fontSize: 16.0, color: Color(0xff131415), fontFamily: 'Nunito'),
        suffixIcon: SvgPicture.asset(
          'assets/forward_arrow.svg',
          fit: BoxFit.scaleDown,
          height: ScreenUtil().setWidth(16),
          width: ScreenUtil().setWidth(16),
          color: Color(0xff2A6E91),
        ),
        prefixIcon: SvgPicture.asset(
          icon,
          color: Color(0xff131415),
          height: ScreenUtil().setWidth(16),
          width: ScreenUtil().setWidth(16),
          fit: BoxFit.scaleDown,
        ));
  }

  Widget tags() {
    return CustomScrollView(
      shrinkWrap: true,
      slivers: <Widget>[
        SliverList(
            delegate: SliverChildListDelegate([
          Container(
            decoration: BoxDecoration(
                color: Color(0xffffffff),
                border: Border(
                    bottom: BorderSide(
                        color: Color(0xffE8EEF4),
                        width: ScreenUtil().setWidth(1)))),
            margin: EdgeInsets.only(bottom: ScreenUtil().setHeight(8)),
            child: _tags2,
          ),
        ])),
      ],
    );
  }

  Widget get _tags2 {
    ItemTagsCombine combine = ItemTagsCombine.onlyText;

    return Tags(
      key: Key("2"),
      symmetry: false,
      columns: 0,
      horizontalScroll: true,
      verticalDirection: VerticalDirection.down,
      heightHorizontalScroll: 60 * (ScreenUtil().setSp(12) / 14),
      itemCount: selectCategories.length,
      itemBuilder: (index) {
        final item = selectCategories[index];
        return ItemTags(
          key: Key(index.toString()),
          index: index,
          title: item.name!,
          textColor: Color(0xff131415),
          textActiveColor: Color(0xff131415),
          pressEnabled: false,
          elevation: 0.0,
          activeColor: Color(0xffFAFCFC),
          border: Border.all(
              color: Color(0xffE8EEF4), width: ScreenUtil().setWidth(1)),
          combine: combine,
          image: null,
          icon: null,
          removeButton: null,
          textScaleFactor:
              utf8.encode(item.name!.substring(0, 1)).length > 2 ? 0.8 : 1,
          textStyle: TextStyle(
              fontSize: ScreenUtil().setSp(12), fontWeight: FontWeight.w300),
        );
      },
    );
  }
}
