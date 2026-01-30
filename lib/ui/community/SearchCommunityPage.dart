import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/community.dart';
import 'package:vendeex_mobile_app/domain/model/user_profile.dart';
import 'package:vendeex_mobile_app/generated/l10n.dart';
import 'package:vendeex_mobile_app/ui/GooglePlacePage.dart';
import 'package:vendeex_mobile_app/ui/community/DetailCommunityPage.dart';
import 'package:vendeex_mobile_app/ui/community/UserRequestCommunityPage.dart';
import 'package:vendeex_mobile_app/ui/community/all_community_bloc.dart';
import 'package:vendeex_mobile_app/utils/custom_widget.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class SearchCommunityPage extends StatefulWidget {
  final VoidCallback? onGetCount;

  const SearchCommunityPage({Key? key, this.onGetCount}) : super(key: key);

  @override
  _SearchCommunityState createState() => _SearchCommunityState();
}

class _SearchCommunityState
    extends WidgetSate<SearchCommunityPage, AllCommunityBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  final GlobalKey<FormBuilderState> _fbKey = GlobalKey<FormBuilderState>();
  late int page;
  final _scrollController = ScrollController();
  List<Community> communityList = [];
  late UserProfile userProfile;
  String searchText = "";
  String coordinates = "";
  late int totalItems;
  final TextEditingController _controllerLocation = TextEditingController();

  goToGooglePlace(BuildContext context) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(child: GooglePlacePage())),
    );
    if (results != null) {
      if (results.containsKey('lat') && results.containsKey('lng')) {
        coordinates = "${results['lng']},${results['lat']}";
        page = 1;
        bloc!.getNextListPage(page,
            search: searchText, coordinates: coordinates);
      }

      if (results.containsKey('location')) {
        setState(() {
          _controllerLocation.text = results['location'];
        });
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
      if (data is CommunityList) {
        setState(() {
          if (page == 1) {
            communityList = data.communityListResponse.dataList!;
          } else {
            communityList.addAll(data.communityListResponse.dataList!);
          }
          page++;
          totalItems = data.communityListResponse.totalItems!;
        });
      } else if (data is JoinCommunitySuccess) {
        widget.onGetCount!();
        page = 1;
        bloc!.getNextListPage(page,
            search: searchText, coordinates: coordinates);
      } else if (data is LeaveCommunitySuccess) {
        widget.onGetCount!();
        page = 1;
        bloc!.getNextListPage(page,
            search: searchText, coordinates: coordinates);
      } else if (data is DeleteCommunitySuccess) {
        widget.onGetCount!();
        page = 1;
        bloc!.getNextListPage(page,
            search: searchText, coordinates: coordinates);
      } else if (data is Profile) {
        setState(() {
          userProfile = data.userProfile;
          bloc!.getNextListPage(page,
              search: searchText, coordinates: coordinates);
        });
      }
    });
    page = 1;
    bloc!.getProfile();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    TextStyle fieldStyle = TextStyle(
        color: phoneCodeColor,
        fontSize: ScreenUtil().setSp(16),
        fontFamily: 'Nunito');
    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        elevation: 3.0,
        title: Text(
          "Search for community",
          style: TextStyle(
              color: Color(0xff131415),
              fontSize: ScreenUtil().setSp(20),
              fontWeight: FontWeight.w700),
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
                               onSubmitted: (value) {
                                 page = 1;
                                 searchText = value.toString();
                                 bloc!.getNextListPage(page,
                                     search: searchText,
                                     coordinates: coordinates);
                               },
                              maxLines: 1,
                              textCapitalization: TextCapitalization.words,
                              decoration: _getInputDecorationSearch(
                                  'Title of Community'),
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
                              ),
                              validator: FormBuilderValidators.compose([
                                FormBuilderValidators.required(context,
                                    errorText:
                                        S.of(context).fieldCannotBeEmpty),
                              ]),
                              keyboardType: TextInputType.text,
                            ),
                          ],
                        )),
                    Expanded(
                        child: communityList.isNotEmpty
                            ? RefreshIndicator(
                                child: NotificationListener<ScrollNotification>(
                                  onNotification: _handleScrollNotification,
                                  child: ListView.builder(
                                    itemCount: calculateListItemCount(
                                        communityList, snapshot),
                                    controller: _scrollController,
                                    padding: EdgeInsets.only(
                                        top: ScreenUtil().setHeight(4)),
                                    shrinkWrap: true,
                                    itemBuilder: (context, index) {
                                      return index >= communityList.length
                                          ? _buildLoaderListItem()
                                          : _buildDataListItem(
                                              communityList[index]);
                                    },
                                  ),
                                ),
                                onRefresh: _refreshList,
                              )
                            : Padding(
                                padding:
                                    EdgeInsets.all(ScreenUtil().setWidth(24)),
                                child: Center(
                                  child: Column(
                                    children: [
                                      SvgPicture.asset(
                                          "assets/placeholder_search_placeholder.svg"),
                                      SizedBox(
                                        height: ScreenUtil().setHeight(16),
                                      ),
                                      Text(
                                        "Search for community",
                                        style: TextStyle(
                                            color: Color(0xff131415),
                                            fontSize: ScreenUtil().setSp(17),
                                            fontWeight: FontWeight.w700),
                                      ),
                                      SizedBox(
                                        height: ScreenUtil().setHeight(8),
                                      ),
                                      Text(
                                          "E.g.: try ‘Smartphones’, ‘Fishing’ or ‘Sporting’",
                                          style: TextStyle(
                                              color: Color(0xff6C757D),
                                              fontSize: ScreenUtil().setSp(14),
                                              fontWeight: FontWeight.w400)),
                                    ],
                                  ),
                                ),
                              ))
                  ],
                ),
                inAsyncCall: ((!snapshot.hasData) ||
                    snapshot.hasData && snapshot.data is Loading && page == 1));
          }),
    );
  }

  Future<void> _refreshList() async {
    widget.onGetCount!();
    page = 1;
    bloc!.getNextListPage(page, search: searchText, coordinates: coordinates);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollEndNotification &&
        _scrollController.position.extentAfter == 0) {
      if (communityList.length < totalItems)
        bloc!.getNextListPage(page,
            search: searchText, coordinates: coordinates);
    }

    return false;
  }

  int calculateListItemCount(
      List<Community> communityList, AsyncSnapshot<AppState> snapshot) {
    if (!(snapshot.data is Loading)) {
      return communityList.length;
    } else {
      // + 1 for the loading indicator
      return communityList.length + 1;
    }
    return communityList.length;
  }

  Widget _buildLoaderListItem() {
    return Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildDataListItem(Community community) {
    bool isOwner = false;
    bool isEnabled = (community.status == 1 &&
        community.isActive! &&
        !community.isJoinPending!);
    isOwner = community.isOwner!;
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
        height: ScreenUtil().setWidth(172),
        margin: EdgeInsets.only(
            top: ScreenUtil().setHeight(8),
            bottom: ScreenUtil().setHeight(8),
            left: ScreenUtil().setWidth(16),
            right: ScreenUtil().setWidth(16)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            getViewCommunity(community),
            Divider(
              thickness: ScreenUtil().setWidth(1),
              height: ScreenUtil().setWidth(1),
              color: Color(0xffE8EEF4),
            ),
            Expanded(
                child: Container(
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Visibility(
                    child: Expanded(
                        child: Text(
                      (!community.isJoinPending! && !community.isAvailability!) &&
                              (community.isPrivate! && !isOwner)
                          ? 'Approved'
                          : (community.isJoinPending! &&
                                      community.isAvailability!) &&
                                  (community.isPrivate! && !isOwner)
                              ? 'Waiting'
                              : '',
                      style: TextStyle(
                          color: (!community.isJoinPending! &&
                                  !community.isAvailability!)
                              ? Color(0xff2BB473)
                              : Color(0xffF7B500),
                          fontSize: ScreenUtil().setSp(12),
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w700),
                    )),
                    visible: (community.isPrivate! &&
                            !isOwner &&
                            !(!community.isJoinPending! &&
                                community.isAvailability!)) ||
                        !(community.isPrivate! && isOwner),
                  ),
                  Visibility(
                    child: Expanded(
                      child: GestureDetector(
                          child: Container(
                              alignment: Alignment.center,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.person_add,
                                    size: ScreenUtil().setWidth(20),
                                    color: Color(0xff2BB473),
                                  ),
                                  SizedBox(
                                    width: ScreenUtil().setWidth(8),
                                  ),
                                  Text(
                                    'Join Requests (${community.countPrivateJoin})',
                                    style: TextStyle(
                                        color: Color(0xff131415),
                                        fontSize: ScreenUtil().setSp(12),
                                        fontFamily: 'Nunito',
                                        fontWeight: FontWeight.w700),
                                  ),
                                ],
                              )),
                          onTap: () => {
                                if (community.countPrivateJoin! > 0)
                                  goToUsersCommunity(
                                      context, community.id!, community.name!)
                              }),
                    ),
                    visible: community.isPrivate! && isOwner,
                  ),
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                  ),
                  Expanded(
                      child: GestureDetector(
                    child: Container(
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            !community.isAvailability! && isEnabled
                                ? (isOwner
                                    ? Icon(
                                        Icons.delete_outline,
                                        size: ScreenUtil().setWidth(20),
                                        color: Color(0xffF46767),
                                      )
                                    : Icon(
                                        Icons.exit_to_app,
                                        size: ScreenUtil().setWidth(20),
                                        color: Color(0xff2A6E91),
                                      ))
                                : Icon(
                                    Icons.person_add,
                                    size: ScreenUtil().setWidth(20),
                                    color: Color(0xff2BB473),
                                  ),
                            SizedBox(
                              width: ScreenUtil().setWidth(8),
                            ),
                            Text(
                              !community.isAvailability! && isEnabled
                                  ? (isOwner
                                      ? "Delete community"
                                      : "Leave community")
                                  : "Join community",
                              style: TextStyle(
                                  color: Color(0xff131415),
                                  fontSize: ScreenUtil().setSp(12),
                                  fontFamily: 'Nunito',
                                  fontWeight: FontWeight.w700),
                            )
                          ],
                        )),
                    onTap: isEnabled
                        ? () => {
                              !community.isAvailability! && isEnabled
                                  ? (isOwner
                                      ? showDialogDeleteCommunity(community.id!)
                                      : showDialogLeaveCommunity(community.id!))
                                  : bloc!.joinCommunity(community.id!)
                            }
                        : null,
                  ))
                ],
              ),
              padding: EdgeInsets.only(
                  left: ScreenUtil().setWidth(24),
                  right: ScreenUtil().setWidth(24)),
            ))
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
        if (!community.isAvailability! && isEnabled)
          goToCommunityRequests(context, community);
      },
    );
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

  void showDialogDeleteCommunity(String id) async {
    await showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        cancelButton: CupertinoActionSheetAction(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(
            'Cancel',
            style: TextStyle(
                color: Color(0xff131415),
                fontSize: ScreenUtil().setWidth(17),
                fontWeight: FontWeight.w700),
          ),
        ),
        title: Column(
          children: [
            Icon(
              Icons.delete_outline,
              size: ScreenUtil().setWidth(40),
              color: Color(0xffF46767),
            ),
            Text(
              'Do you want to delete your community?',
              style: TextStyle(
                  color: Color(0xff131415),
                  fontSize: ScreenUtil().setWidth(20),
                  fontWeight: FontWeight.w700),
            )
          ],
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              bloc!.deleteCommunity(id);
              Navigator.pop(context);
            },
            child: Text(
              'Delete community',
              style: TextStyle(
                  color: Color(0xff2BB473),
                  fontSize: ScreenUtil().setWidth(17),
                  fontWeight: FontWeight.w700),
            ),
          )
        ],
      ),
    );
  }

  void showDialogLeaveCommunity(
    String id,
  ) async {
    await showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        cancelButton: CupertinoActionSheetAction(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(
            'Cancel',
            style: TextStyle(
                color: Color(0xff131415),
                fontSize: ScreenUtil().setWidth(17),
                fontWeight: FontWeight.w700),
          ),
        ),
        title: Column(
          children: [
            Icon(
              Icons.exit_to_app,
              size: ScreenUtil().setWidth(40),
              color: Color(0xff2A6E91),
            ),
            Text(
              'Do you want to leave this community?',
              style: TextStyle(
                  color: Color(0xff131415),
                  fontSize: ScreenUtil().setWidth(20),
                  fontWeight: FontWeight.w700),
            )
          ],
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              bloc!.leaveCommunity(id);
              Navigator.pop(context);
            },
            child: Text(
              'Leave community',
              style: TextStyle(
                  color: Color(0xff2BB473),
                  fontSize: ScreenUtil().setWidth(17),
                  fontWeight: FontWeight.w700),
            ),
          )
        ],
      ),
    );
  }

  goToUsersCommunity(
      BuildContext context, String id, String nameCommunity) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: UserRequestCommunityPage(
                idCommunity: id,
                nameCommunity: nameCommunity,
              ))),
    );
    widget.onGetCount!();
    page = 1;
    bloc!.getNextListPage(page, search: searchText, coordinates: coordinates);
  }

  goToCommunityRequests(
    BuildContext context,
    Community community,
  ) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: DetailCommunityPage(
                community: community,
              ))),
    );
    widget.onGetCount!();
    page = 1;
    bloc!.getNextListPage(page, search: searchText, coordinates: coordinates);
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

  InputDecoration _getInputDecorationLocation(String hintText) {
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
          color: Color(0xffBFCFCE),
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w300),
      hintStyle: TextStyle(
          fontSize: 16.0, color: Color(0xffBFCFCE), fontFamily: 'Nunito'),
      suffixIcon:SvgPicture.asset(
        'assets/forward_arrow.svg',
        fit: BoxFit.scaleDown,
        height: ScreenUtil().setWidth(16),
        width: ScreenUtil().setWidth(16),color: Color(0xff2A6E91),
      ),
      prefixIcon: SvgPicture.asset("assets/icon_location.svg", color: Color(0xff131415),height: ScreenUtil().setWidth(16),
        width: ScreenUtil().setWidth(16),fit: BoxFit.scaleDown,)
    );
  }
}
