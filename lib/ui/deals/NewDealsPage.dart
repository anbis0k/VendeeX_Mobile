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
import 'package:vendeex_mobile_app/domain/model/deals.dart';
import 'package:vendeex_mobile_app/ui/deals/DealsFeedbackPage.dart';
import 'package:vendeex_mobile_app/ui/deals/DetailDealsPage.dart';
import 'package:vendeex_mobile_app/ui/deals/deals_main_bloc.dart';
import 'package:vendeex_mobile_app/utils/app_utils.dart';
import 'package:vendeex_mobile_app/utils/custom_widget.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';
import 'package:vendeex_mobile_app/ui/stripe/checkout/stripe_checkout_mobile.dart';

class NewDealsPage extends StatefulWidget {
  @override
  _NewDealsState createState() => _NewDealsState();
}

class _NewDealsState extends WidgetSate<NewDealsPage, DealsMainBloc>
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
      if (data is NewDealsList) {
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
        bloc!.getNextListPage(page);
      } else if (data is PayDealSuccess) {
        openStripe(data.token!);
      } else if (data is MakeDealsSuccess) {
        page = 1;
        bloc!.getNextListPage(page);
      } else if (data is StartDeliverDealsSuccess) {
        page = 1;
        bloc!.getNextListPage(page);
      } else if (data is PickUpDealsSuccess) {
        page = 1;
        bloc!.getNextListPage(page);
      } else if (data is PickUpRentDealsSuccess) {
        page = 1;
        bloc!.getNextListPage(page);
      } else if (data is ClaimDealsSuccess) {
        page = 1;
        bloc!.getNextListPage(page);
      } else if (data is InUseDealsSuccess) {
        page = 1;
        bloc!.getNextListPage(page);
      } else if (data is AbortDealsSuccess) {
        page = 1;
        bloc!.getNextListPage(page);
      }
      else if (data is CloseDealsSuccess) {
        page = 1;
        bloc!.getNextListPage(page);
      }
    });
    page = 1;
    bloc!.getNextListPage(page);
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
    bloc!.getNextListPage(page);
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
    bloc!.getNextListPage(page);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollEndNotification &&
        _scrollController.position.extentAfter == 0) {
      if (dealsList.length < totalItems) bloc!.getNextListPage(page);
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
                    child: isAction(deals)
                        ? GFButton(
                            onPressed: () {
                              actionFunction(deals);
                            },
                            color: primary,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  deals.isPickup==0?textActionDeal[deals.status!]:textActionDealIsPickUp[deals.status!],
                                  style: TextStyle(
                                      fontSize: ScreenUtil().setSp(12),
                                      fontWeight: FontWeight.w700),
                                ),
                                SvgPicture.asset('assets/arrow_go.svg')
                              ],
                            ),
                          )
                        : notAction(),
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

  void actionFunction(Deal deals) {
    switch (deals.status) {
      case 0:
        bloc!.makeDeal(deals.id!);
        break;
      case 1:
        bloc!.payDeal(DealPay(
            name: deals.title,
            amount: deals.totalCost,
            dealId: deals.id,
            image: deals.photo));
        break;
      case 2:
        bloc!.startDeliverDeal(deals.id!);
        break;
      case 3:
        bloc!.pickUpDeal(deals.id!);
        break;
      case 4:
        bloc!.inUseDeal(deals.id!);
        break;
      case 5:
        bloc!.startDeliverDeal(deals.id!);
        break;
      case 6:
        bloc!.pickUpDeal(deals.id!);
        break;
      case 7:bloc!.closeDeal(deals.id!);
        break;
      case 8:goToFeedBack(context,deals);
        break;
      case 9:goToFeedBack(context,deals);
        break;
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  goToFeedBack(BuildContext context, Deal deals) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
              child: DealsFeedBackPage(deals: deals,

              ))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        page = 1;
        bloc!.getNextListPage(page);
      }
    }
  }



  goToDetailDeal(BuildContext context, Deal deals) async {
    final results = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ThemeConsumer(
              child: DetailDealsPage(deal: deals,

              ))),
    );
    if (results != null && results.containsKey('isUpdate')) {
      if (results['isUpdate']) {
        page = 1;
        bloc!.getNextListPage(page);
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

  bool isAction(Deal deals) {
    bool b = false;
    if (deals.role == "Buyer") {
      if (deals.status == 1 ||
          (deals.status == 2&&deals.isPickup==1) ||
          deals.status == 3 ||
          deals.status == 4 ||
          deals.status == 5 ||
          deals.status == 7) {
        b = true;
      } else {
        b = false;
      }
    } else {
      if (deals.status == 0 ||
          (deals.status == 2&&deals.isPickup==0) ||
          deals.status == 6 ||
          deals.status == 8
           ) {
        b = true;
      } else {
        b = false;
      }
    }
    return b;
  }
}
