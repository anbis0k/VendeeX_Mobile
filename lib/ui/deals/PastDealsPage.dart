import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:getwidget/getwidget.dart';

import 'package:theme_provider/theme_provider.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/data/response/deal_detail_response.dart';
import 'package:vendeex_mobile_app/ui/deals/DealsFeedbackPage.dart';
import 'package:vendeex_mobile_app/ui/deals/DetailDealsPage.dart';
import 'package:vendeex_mobile_app/ui/deals/deals_main_bloc.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/custom_widget.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';
import 'package:vendeex_mobile_app/ui/stripe/checkout/stripe_checkout_mobile.dart';

class PastDealsPage extends StatefulWidget {
  final String? userId;

  const PastDealsPage({Key? key, this.userId}) : super(key: key);

  @override
  _PastDealsState createState() => _PastDealsState();
}

class _PastDealsState extends WidgetSate<PastDealsPage, DealsMainBloc>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  late int page;
  final _scrollController = ScrollController();
  List<Deal> dealsList = [];
  late int totalItems;

  @override
  void initState() {
    bloc!.streamController.stream.listen((data) {
      if (data is Failure) {
        showError(data.message);
        if ((data.codeError != null && data.codeError == 403) ||
            (data.codeError != null && data.codeError == 401)) {}
      }
      if (data is PastDealsList) {
        setState(() {
          if (page == 1) {
            dealsList = data.newDealsResponse.data!;
          } else {
            dealsList.addAll(data.newDealsResponse.data!);
          }
          page++;
          totalItems = data.newDealsResponse.totalItems!;
        });
      } else if (data is Success) {
        page = 1;
        bloc!.getPastDeals(page);
      } else if (data is FeedbackDealsSuccess) {
        page = 1;
        bloc!.getPastDeals(page);
      }
    });

    page = 1;
    bloc!.getPastDeals(page);
    super.initState();
  }

  openStripe(String sessionId) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) =>
              ThemeConsumer(child: CheckoutPage(sessionId: sessionId))),
    );
    page = 1;
    bloc!.getPastDeals(page);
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
                child: RefreshIndicator(
                  child: dealsList.isEmpty
                      ? emptyList()
                      : NotificationListener<ScrollNotification>(
                          onNotification: _handleScrollNotification,
                          child: ListView.builder(
                            itemCount:
                                calculateListItemCount(dealsList, snapshot),
                            controller: _scrollController,
                            padding:
                                EdgeInsets.only(top: ScreenUtil().setHeight(4)),
                            shrinkWrap: true,
                            itemBuilder: (context, index) {
                              return index >= dealsList.length
                                  ? _buildLoaderListItem()
                                  : _buildDataListItem(dealsList[index]);
                            },
                          ),
                        ),
                  onRefresh: _refreshList,
                ),
                inAsyncCall: ((!snapshot.hasData) ||
                    snapshot.hasData && snapshot.data is Loading));
          }),
    );
  }

  Future<void> _refreshList() async {
    page = 1;
    bloc!.getPastDeals(page);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollEndNotification &&
        _scrollController.position.extentAfter == 0) {
      if (dealsList.length < totalItems) bloc!.getPastDeals(page);
    }

    return false;
  }

  int calculateListItemCount(
      List<Deal> requestList, AsyncSnapshot<AppState> snapshot) {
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

  Widget _buildDataListItem(Deal deals) {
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
            top: ScreenUtil().setHeight(8),
            bottom: ScreenUtil().setHeight(8),
            left: ScreenUtil().setWidth(16),
            right: ScreenUtil().setWidth(16)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            getViewDeals(deals),
            Divider(
              thickness: ScreenUtil().setWidth(1),
              height: ScreenUtil().setWidth(1),
              color: Color(0xffE8EEF4),
            ),
            Container(
              height: ScreenUtil().setHeight(40),
              padding: EdgeInsets.only(
                  left: ScreenUtil().setWidth(8),
                  right: ScreenUtil().setWidth(8),
                  top: ScreenUtil().setHeight(4),
                  bottom: ScreenUtil().setHeight(4)),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Expanded(
                    child: Text(
                      statusTextDeal[deals.status!],
                      style: TextStyle(
                          fontSize: ScreenUtil().setSp(12),
                          color: statusColorDeal[deals.status!],
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                  SizedBox(
                    width: ScreenUtil().setWidth(33),
                  ),
                  Expanded(
                    child: (deals.member!.id == widget.userId &&
                                (deals.member!.feedback != null ||
                                    deals.member!.claimMessage != null)) ||
                            (deals.vendor!.id == widget.userId &&
                                (deals.vendor!.feedback != null ||
                                    deals.vendor!.claimMessage != null)) ||
                            deals.status! > 12
                        ? notAction()
                        : GFButton(
                            onPressed: () {
                              goToFeedBack(context, deals);
                            },
                            color: primary,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  deals.isPickup == 0
                                      ? textActionDeal[deals.status!]
                                      : textActionDealIsPickUp[deals.status!],
                                  style: TextStyle(
                                      fontSize: ScreenUtil().setSp(12),
                                      fontWeight: FontWeight.w700),
                                ),
                                SvgPicture.asset('assets/arrow_go.svg')
                              ],
                            ),
                          ),
                  )
                ],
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
        goToDetailDeal(context, deals);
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

  goToDetailDeal(BuildContext context, Deal deals) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: DetailDealsPage(
                deal: deals,
              ))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        page = 1;
        bloc!.getNextListPage(page);
      }
    }
  }

  Widget notAction() {
    return Text(
      'No actions required',
      style: TextStyle(
          color: Color(0xff6C757D),
          fontSize: ScreenUtil().setSp(12),
          fontWeight: FontWeight.w700,
          fontFamily: 'Nunito'),
      textAlign: TextAlign.end,
    );
  }

  goToFeedBack(BuildContext context, Deal deals) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
                  child: DealsFeedBackPage(
                deals: deals,
              ))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        page = 1;
        bloc!.getNextListPage(page);
      }
    }
  }
}
