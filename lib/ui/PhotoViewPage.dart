import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:photo_view/photo_view.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

class PhotoViewPage extends StatelessWidget {
  final String image;

  const PhotoViewPage({Key? key, required this.image}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: btnBack),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
          child: PhotoView(
        backgroundDecoration: BoxDecoration(color: Colors.white),
        imageProvider: NetworkImage(image),
      )),
    );
    return Stack(
      children: [
        Container(
            child: PhotoView(
          backgroundDecoration: BoxDecoration(color: Colors.white),
          imageProvider: NetworkImage(image),
        )),
        Positioned(
          child: Container(
            child: GestureDetector(
              child: Icon(
                Icons.arrow_back, color: btnBack,
              ),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: [Colors.white, Colors.transparent],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter)),
          ),
          left: 0,
          top: 0,
          right: 0,
        )
      ],
    );
  }
}
