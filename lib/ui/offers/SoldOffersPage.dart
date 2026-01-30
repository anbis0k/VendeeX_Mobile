import 'dart:ui';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/offers.dart';
import 'package:vendeex_mobile_app/ui/offers/my_offers_bloc.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/custom_widget.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/ui/request/AddRequestPage.dart';

class SoldOffersPage extends StatefulWidget {
  @override
  _SoldOffersState createState() => _SoldOffersState();
}

class _SoldOffersState extends WidgetSate<SoldOffersPage, MyOffersBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  late int page;
  late int totalItems;
  final _scrollController = ScrollController();
  List<OfferItem> requestList = [];

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if (data is SoldOffersList) {
        setState(() {
          if (page == 1) {
            requestList = data.offersResponse.dataList!;
          } else {
            requestList.addAll(data.offersResponse.dataList!);
          }
          page++;
          totalItems = data.offersResponse.totalItems!;
        });
      } else if (data is Success) {
        page = 1;
        bloc!.getSoldNextListPage(page);
      }
    });

    page = 1;
    bloc!.getSoldNextListPage(page);
    super.initState();
  }

  deleteFunction(String idRequest) {
    bloc!.deleteOffer(idRequest);
  }

  void showDialogDeleteOffer(String id) {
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

  goToAddRequest(BuildContext context) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) =>
              ThemeConsumer(child: AddRequestPage(androidFusedLocation: true))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        page =1;
        bloc!.getSoldNextListPage(page);
      }
    }
  }

  @override
  Widget build(BuildContext context) {


    return Scaffold(
      key: _scaffoldKey,
      resizeToAvoidBottomInset: true,
      body: StreamBuilder(
          stream: bloc!.streamController.stream,
          builder: (context, AsyncSnapshot<AppState> snapshot) {
            return ModalProgressHUD(
                color: Colors.white,
                opacity: 0.8,
                progressIndicator: LoadingWidget(),
                child: RefreshIndicator( child: requestList.isEmpty
                    ? emptyList()
                    : NotificationListener<ScrollNotification>(
                  onNotification: _handleScrollNotification,
                  child: ListView.builder(
                    itemCount: calculateListItemCount(requestList,snapshot),
                    controller: _scrollController,
                    padding:
                    EdgeInsets.only(top: ScreenUtil().setHeight(4)),
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      return index >= requestList.length
                          ? _buildLoaderListItem()
                          : _buildDataListItem(requestList[index]);
                    },
                  ),
                ),  onRefresh: _refreshList,),
                inAsyncCall: ((!snapshot.hasData) ||
                    snapshot.hasData && snapshot.data is Loading));
          }),
    );
  }

  Future<void> _refreshList() async {
    page = 1;
    bloc!.getSoldNextListPage(page);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollEndNotification &&
        _scrollController.position.extentAfter == 0) {
      if (requestList.length < totalItems) bloc!.getSoldNextListPage(page);
    }

    return false;
  }

  int calculateListItemCount(
      List<OfferItem> offerstList, AsyncSnapshot<AppState> snapshot) {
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


  Widget _buildDataListItem(OfferItem offerItem) {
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
        margin: EdgeInsets.only(
          top: ScreenUtil().setHeight(8), left: ScreenUtil().setWidth(16),right: ScreenUtil().setWidth(16),
          bottom: ScreenUtil().setHeight(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            getViewOffer(offerItem),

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

      },
    );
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


  Widget lineOffers(String title, String text) {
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
