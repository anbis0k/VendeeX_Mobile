import 'dart:ui';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/ui/request/AddRequestPage.dart';
import 'package:vendeex_mobile_app/ui/request/EditRequestPage.dart';
import 'package:vendeex_mobile_app/ui/request/my_request_bloc.dart';
import 'package:vendeex_mobile_app/utils/custom_widget.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';

class AllRequestPage extends StatefulWidget {
  @override
  _AllRequestState createState() => _AllRequestState();
}

class _AllRequestState extends WidgetSate<AllRequestPage, MyRequestBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  late int page;
  final _scrollController = ScrollController();
  List<RequestItem> requestList = [];
  UserProfile? userProfile;
  late int totalItems;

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
          if (page == 1) {
            requestList = data.publicRequestResponse.dataList!;
          } else {
            requestList.addAll(data.publicRequestResponse.dataList!);
          }
          page++;
          totalItems = data.publicRequestResponse.totalItems!;
        });
      } else if (data is Success) {
        page = 1;
        bloc!.getAllNextListPage(page);
      } else if (data is Profile) {
        setState(() {
          userProfile = data.userProfile;
        });
      }
    });
    page = 1;
    bloc!.getProfile();
    bloc!.getAllNextListPage(page);
    super.initState();
  }

  deleteFunction(String idRequest) {
    bloc!.deleteRequest(idRequest);
  }
  goToAddRequest(BuildContext context) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) =>
              ThemeConsumer(child: AddRequestPage(androidFusedLocation: true))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {}
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        elevation: 0.0,
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: SvgPicture.asset('assets/icon_create.svg'),
            onPressed: () {
              goToAddRequest(context);
            },
          ),
          IconButton(
            icon: SvgPicture.asset('assets/icon_search.svg'),
            onPressed: () {
              goToFilterRequest(context);
            },
          ),
          IconButton(
            icon: SvgPicture.asset('assets/icon_profile_active.svg'),
            onPressed: () {
              goToProfile(context);
            },
          ),
        ],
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
                    Expanded(
                      child: RefreshIndicator(
                        child: !((!snapshot.hasData) ||
                            snapshot.hasData && snapshot.data is Loading)&&requestList.isEmpty
                            ? Center(
                                child: Text("There are no data to display."),
                              )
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
    page = 1;
    bloc!.getAllNextListPage(page);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollEndNotification &&
        _scrollController.position.extentAfter == 0) {
      if (requestList.length < totalItems) bloc!.getAllNextListPage(page);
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
                  userProfile?.id == requestItem.userId
                      ? "You received ${requestItem.countOffers} " +
                          ((requestItem.offerCount! > 1) ? "offers" : "offer")
                      : "You made ${requestItem.countOffers} " +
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
      itemCount: requestItem.itemCount,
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
        page = 1;
        bloc!.getAllNextListPage(page);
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
}
