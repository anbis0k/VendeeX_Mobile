import 'dart:io';
import 'dart:ui';

import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:vendeex_mobile_app/core/contants.dart';
import 'package:vendeex_mobile_app/core/widget_state.dart';
import 'package:vendeex_mobile_app/domain/model/help.dart';
import 'package:vendeex_mobile_app/ui/deals/deals_main_bloc.dart';
import 'package:vendeex_mobile_app/utils/loading.dart';
import 'package:vendeex_mobile_app/utils/navigator.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';

class HowItWorksPage extends StatefulWidget {
  @override
  _HowItWorksState createState() => _HowItWorksState();
}

class _HowItWorksState extends WidgetSate<HowItWorksPage, DealsMainBloc>
    with SingleTickerProviderStateMixin {
  bool isLoading = true;
  List<KindOfHelp> listHelp = [];

  @override
  void initState() {
    listHelp.add(KindOfHelp(
        title: "Buyers", image: "assets/icon_buyers.svg", url: "buyers"));
    listHelp.add(KindOfHelp(
        title: "Sellers", image: "assets/icon_sellers.svg", url: "sellers"));
    listHelp.add(KindOfHelp(
        title: "Charities",
        image: "assets/icon_charities.svg",
        url: "charities"));
    listHelp.add(KindOfHelp(
        title: "Legal Stuff",
        image: "assets/icon_legal_stuff.svg",
        url: "legal-stuff"));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0.0,
        title: Text(
          "How it Works",
          style: TextStyle(
              color: Colors.white,
              fontSize: ScreenUtil().setSp(20),
              fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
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
                child: Container(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: double.infinity,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: ExtendedAssetImageProvider(
                                'assets/image_how_it_works.png'),
                            fit: BoxFit.fitWidth,
                          ),
                        ),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
                          child: Container(
                            decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.0)),
                          ),
                        ),
                      ),
                      Container(
                        height: double.infinity,
                        width: double.infinity,
                        child: Center(heightFactor: double.infinity,
                          child: getType(),
                        ),
                      ),
                    ],
                  ),
                  height: double.infinity,
                  width: double.infinity,
                ),
                inAsyncCall: (snapshot.hasData && snapshot.data is Loading));
          }),
    );
  }

  Widget getType() {
    return Container(
      padding: EdgeInsets.only(top: ScreenUtil().setHeight(50)),
      margin: EdgeInsets.only(
          right: ScreenUtil().setWidth(12), left: ScreenUtil().setWidth(12)),
      alignment: Alignment.center,
      child: GridView.builder(
        itemCount: listHelp.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: ScreenUtil().setWidth(4),
          childAspectRatio: 1,
          mainAxisSpacing: ScreenUtil().setWidth(4),
        ),
        itemBuilder: (BuildContext context, int index) {
          return _buildItem(index);
        },
      ),
    );
  }

  Widget _buildItem(
    int index,
  ) {
    KindOfHelp kindOfHelp = listHelp[index];
    return GestureDetector(
      child: Container(
          alignment: Alignment.center,
          color: Colors.white,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                kindOfHelp.image!,
                fit: BoxFit.fill,
                height: ScreenUtil().setWidth(88),
                width: ScreenUtil().setWidth(88),
              ),
              SizedBox(
                height: ScreenUtil().setWidth(10),
              ),
              Text(
                kindOfHelp.title!,
                style: TextStyle(
                    color: Color(0xff131415),
                    fontSize: ScreenUtil().setSp(17),
                    fontWeight: FontWeight.w700),
              )
            ],
          )),
      onTap: () {
        goToFaq(context, "${Constants.server_url}/${kindOfHelp.url}");
      },
    );
  }
}
