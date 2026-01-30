import 'dart:ui';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:extended_image/extended_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/model/requestItem.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/ui/request/AddRequestPage.dart';
import 'package:vendeex_mobile_app/ui/request/EditRequestPage.dart';
import 'package:vendeex_mobile_app/ui/request/my_request_bloc.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class CommunityRequestPage extends StatefulWidget {
  final Community community;

  const CommunityRequestPage({Key? key, required this.community})
      : super(key: key);

  @override
  _CommunityRequestState createState() => _CommunityRequestState(community);
}

class _CommunityRequestState
    extends WidgetSate<CommunityRequestPage, MyRequestBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  late int page;
  final _scrollController = ScrollController();
  List<RequestItem> requestList = [];
  late final Community community;
  UserProfile? userProfile;
  late int totalItems;

  _CommunityRequestState(this.community);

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
        bloc!.getCommunityListRequestPage(community.id!, page);
      } else if (data is Profile) {
        setState(() {
          userProfile = data.userProfile;
        });
      }
    });

    page = 1;
    bloc!.getProfile();
    bloc!.getCommunityListRequestPage(community.id!, page);
    super.initState();
  }

  goBack(BuildContext context) {
    Navigator.pop(context);
  }

  deleteFunction(String idRequest) {
    bloc!.deleteRequest(idRequest);
  }

  goToAddRequest(BuildContext context) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: AddRequestPage(
                androidFusedLocation: true,
                communityId: community.id,
              ))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        page = 1;
        bloc!.getCommunityListRequestPage(community.id!, page);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: true,
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () {
      //     goToAddRequest(context);
      //   },
      //   child: Icon(Icons.add),
      //   backgroundColor: secondPrimary,
      // ),
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: btnBack),
          onPressed: () => goBack(context),
        ),
        backgroundColor: Color(0xFFFFFFFF),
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
                    Container(
                      width: (MediaQuery.of(context).size.width),
                      padding: EdgeInsets.only(
                          top: ScreenUtil().setHeight(4),
                          left: ScreenUtil().setWidth(24),
                          right: ScreenUtil().setWidth(24),
                          bottom: ScreenUtil().setHeight(12)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x80BFCFCE),
                            offset: Offset(0, 1),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              Container(
                                width: ScreenUtil().setWidth(72),
                                height: ScreenUtil().setWidth(58),
                                alignment: Alignment.topCenter,
                                child: ExtendedImage.network(
                                  (community.photo != null &&
                                          community.photo!.isNotEmpty)
                                      ? community.photo!
                                      : "assets/no_photo.png",
                                  width: ScreenUtil().setWidth(56),
                                  height: ScreenUtil().setWidth(56),
                                  handleLoadingProgress: true,
                                  shape: BoxShape.rectangle,
                                  fit: BoxFit.cover,
                                  cache: true,
                                  loadStateChanged: (ExtendedImageState state) {
                                    if (state.extendedImageLoadState ==
                                        LoadState.failed) {
                                      return ExtendedImage.asset(
                                        'assets/no_photo.png',
                                        width: ScreenUtil().setWidth(84),
                                        height: ScreenUtil().setWidth(84),
                                      );
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              Positioned(
                                child: Container(
                                  width: ScreenUtil().setWidth(20),
                                  height: ScreenUtil().setWidth(20),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    community.isPrivate!
                                        ? Icons.lock_rounded
                                        : Icons.lock_open,
                                    color: Color(0xff131415),
                                    size: ScreenUtil().setWidth(12),
                                  ),
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white),
                                ),
                                bottom: 0,
                                right: 0,
                              )
                            ],
                          ),
                          SizedBox(
                            height: ScreenUtil().setHeight(14),
                          ),
                          Text(
                            community.name!,
                            style: TextStyle(
                                color: Color(0xff131415),
                                fontSize: ScreenUtil().setSp(24),
                                fontWeight: FontWeight.w700),
                            maxLines: 1,
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SvgPicture.asset('assets/icon_location.svg'),
                              SizedBox(
                                height: ScreenUtil().setWidth(8),
                              ),
                              Text(
                                community.location!,
                                style: TextStyle(
                                    color: Color(0xff131415),
                                    fontSize: ScreenUtil().setSp(12)),
                                maxLines: 1,
                              ),
                            ],
                          ),
                          Text(
                            community.description!.trim(),
                            style: TextStyle(
                                color: Color(0xff6C757D),
                                fontSize: ScreenUtil().setSp(12)),
                            maxLines: 2,
                            textAlign: TextAlign.start,
                          ),
                        ],
                      ),
                    ),
                    RefreshIndicator(
                      child: requestList.isEmpty
                          ? emptyList()
                          : NotificationListener<ScrollNotification>(
                              onNotification: _handleScrollNotification,
                              child: ListView.builder(
                                physics: AlwaysScrollableScrollPhysics(),
                                itemCount: calculateListItemCount(
                                    requestList, snapshot),
                                controller: _scrollController,
                                padding: EdgeInsets.only(
                                    top: ScreenUtil().setHeight(4)),
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                  return index >= requestList.length
                                      ? _buildLoaderListItem()
                                      : _buildDataListItem(requestList[index]);
                                },
                              ),
                            ),
                      onRefresh: _refreshList,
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
    bloc!.getCommunityListRequestPage(community.id!, page);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollEndNotification &&
        _scrollController.position.extentAfter == 0) {
      if (requestList.length < totalItems)
        bloc!.getCommunityListRequestPage(community.id!, page);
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
        height: ScreenUtil().setWidth(206),
        margin: EdgeInsets.only(
            top: ScreenUtil().setHeight(8),
            bottom: ScreenUtil().setHeight(8),
            left: ScreenUtil().setWidth(16),
            right: ScreenUtil().setWidth(16)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: ScreenUtil().setWidth(178),
              child: Row(
                children: [
                  ExtendedImage.network(
                    (requestItem.images != null &&
                            requestItem.images!.isNotEmpty)
                        ? requestItem.images![0]
                        : "assets/no_photo.png",
                    width: ScreenUtil().setWidth(125),
                    height: ScreenUtil().setWidth(178),
                    handleLoadingProgress: true,
                    shape: BoxShape.rectangle,
                    fit: BoxFit.cover,
                    cache: true,
                    loadStateChanged: (ExtendedImageState state) {
                      if (state.extendedImageLoadState == LoadState.failed) {
                        return ExtendedImage.asset(
                          'assets/no_photo.png',
                          width: ScreenUtil().setWidth(125),
                          height: ScreenUtil().setWidth(178),
                        );
                      }
                      return null;
                    },
                  ),
                  SizedBox(
                    width: ScreenUtil().setWidth(12),
                  ),
                  Expanded(
                      child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        requestItem.title!,
                        style: titleStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        requestItem.description!,
                        style: descriptionsStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(children: [
                        SvgPicture.asset(
                          'assets/icon_offers.svg',
                          fit: BoxFit.cover,
                          color: Color(0xff2BB473),
                          width: ScreenUtil().setWidth(22),
                          height: ScreenUtil().setWidth(22),
                        ),
                        SizedBox(
                          width: ScreenUtil().setWidth(4),
                        ),
                        Text(
                          '\$${requestItem.priceMin} - \$${requestItem.priceMax}',
                          style: TextStyle(
                              color: Color(0xff131415),
                              fontSize: ScreenUtil().setSp(13),
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Nunito'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ]),
                      line('Time:',
                          '${DateFormat('dd MMM yyyy').format(DateTime.parse(requestItem.startTime!))} - ${DateFormat('dd MMM yyyy').format(DateTime.parse(requestItem.endTime!))}'),
                      line('Brand:', requestItem.brand!),
                      line('Listing:',
                          listingTypeOptions[requestItem.listingType!].name!),
                      line('Action:',
                          actionTypeOptions[requestItem.actionType!].name!),
                      line('Location:', requestItem.location!),
                    ],
                  ))
                ],
              ),
            ),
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
                      : 'You made ${requestItem.countOffers} from ${requestItem.countOffers}' +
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

  @override
  void dispose() {
    super.dispose();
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

  bool toBoolean(String str, [bool? strict]) {
    if (strict == true) {
      return str == '1' || str == 'true';
    }
    return str != '0' && str != 'false' && str != '';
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
      // latitude: requestItem.latitude,
      listingType: requestItem.listingType,
      // longitude: requestItem.longitude,
      //postcode: requestItem.location,
      // priceMax: requestItem.priceMax,
      //priceMin: requestItem.priceMin,
      startTime: requestItem.startTime,
      //  images: requestItem.images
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
        bloc!.getCommunityListRequestPage(community.id!, page);
      }
    }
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
