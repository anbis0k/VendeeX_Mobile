import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_place/google_place.dart';
import 'package:vendeex_mobile_app/core/contants.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class GooglePlacePage extends StatefulWidget {
  @override
  _GooglePlaceState createState() => _GooglePlaceState();
}

class _GooglePlaceState extends State<GooglePlacePage> {
  late GooglePlace googlePlace;
  List<AutocompletePrediction> predictions = [];

  @override
  void initState() {
    String apiKey = Constants.googleKey;
    googlePlace = GooglePlace(apiKey);
    super.initState();
  }

  goBack(BuildContext context) {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 2.0,
        title: SvgPicture.asset(
          "assets/logo_VendeeX.svg",
          height: ScreenUtil().setWidth(32),
          fit: BoxFit.fitHeight,
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: btnBack),
          onPressed: () => goBack(context),
        ),
        backgroundColor: Color(0xFFFFFFFF),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Container(
          width: (MediaQuery.of(context).size.width),
          height: MediaQuery.of(context).size.height,
          color: Colors.white,
          padding: EdgeInsets.only(right: 20, left: 20, top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(
                    borderSide:
                        BorderSide(color: Color(0xffBFCFCE), width: 1.0),
                    borderRadius: BorderRadius.circular(2.0),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderSide:
                        BorderSide(color: Color(0xffBFCFCE), width: 1.0),
                    borderRadius: BorderRadius.circular(2.0),
                  ),
                  contentPadding: EdgeInsets.only(
                    right: 16.0,
                    left: 16.0,
                  ),
                  fillColor: Colors.white,
                  hintText: 'Location/Suburb',
                  hintStyle: TextStyle(
                      fontSize: 16.0,
                      color: Color(0xffBFCFCE),
                      fontFamily: 'Nunito'),
                ),
                autofocus: true,
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    autoCompleteSearch(value);
                  } else {
                    if (predictions.length > 0 && mounted) {
                      setState(() {
                        predictions = [];
                      });
                    }
                  }
                },
              ),
              SizedBox(
                height: 10,
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: predictions.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      leading: CircleAvatar(
                        child: SvgPicture.asset('assets/icon_location.svg'),
                        backgroundColor: Colors.transparent,
                      ),
                      title: Text(predictions[index].description!),
                      onTap: () {
                        detailsSearch(predictions[index].placeId!,
                            predictions[index].description!);
                      },
                    );
                  },
                ),
              ),
              Container(
                margin: EdgeInsets.only(top: 10, bottom: 10),
                child: Image.asset("assets/powered_by_google.png"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void autoCompleteSearch(String value) async {
    var result = await googlePlace.autocomplete.get(value);

    if (result != null && result.predictions != null && mounted) {
      setState(() {
        predictions = result.predictions!;
      });
    }
  }

  void detailsSearch(String idPlace, String location) async {
    var result = await googlePlace.details.get(
      idPlace,
    );
    if (result != null && mounted) {
      Navigator.of(context).pop({
        'lat': result.result!.geometry!.location!.lat,
        'lng': result.result!.geometry!.location!.lng,
        'location': location
      });
    }
  }
}
