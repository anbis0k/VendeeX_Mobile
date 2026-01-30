import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vendeex_mobile_app/utils/styles.dart';

enum ImagePickerType { GALLERY, CAMERA }

class ImagePickerHelper extends StatelessWidget {
  const ImagePickerHelper(
      {Key? key,
      required this.onDone,
      required this.isCropped,
      required this.size,
      this.cropStyle = CropStyle.circle})
      : super(key: key);

  final Function(File?) onDone;
  final bool isCropped;
  final Size size;
  final CropStyle cropStyle;

  @override
  Widget build(BuildContext context) {
    return Container(
      child: new Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          new ListTile(
            title: new Text('Gallery '),
            leading: Icon(Icons.image),
            onTap: () async {
              getCroppedImage(ImagePickerType.GALLERY, size.height, size.width)
                  .then((img) {
                Navigator.pop(context);
                onDone(img);
              });
            },
          ),
          new ListTile(
            title: new Text('Camera'),
            leading: Icon(Icons.camera_enhance),
            onTap: () async {
              getCroppedImage(ImagePickerType.CAMERA, size.height, size.width)
                  .then((img) {
                Navigator.pop(context);
                onDone(img);
              });
            },
          ),
          new ListTile(
            leading: Icon(Icons.cancel),
            title: new Text('Cancel', style: new TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              onDone(null);
            },
          ),
        ],
      ),
    );
  }

  Future<File?> getCroppedImage(
      ImagePickerType type, double height, double width) async {
    final picker = ImagePicker();

    return picker
        .getImage(
            source: type == ImagePickerType.CAMERA
                ? ImageSource.camera
                : ImageSource.gallery)
        .then((img) {
      return ImageCropper.cropImage(
          sourcePath: img!.path,
          maxHeight: height.toInt(),
          maxWidth: width.toInt(),
          cropStyle: cropStyle,
          aspectRatio: CropAspectRatio(
              ratioX: height.toDouble(), ratioY: width.toDouble()),
          aspectRatioPresets: [
            CropAspectRatioPreset.original,
          ],
          androidUiSettings: AndroidUiSettings(
              toolbarTitle: 'Cropper',
              toolbarColor: primary,
              toolbarWidgetColor: secondPrimary,
              initAspectRatio: CropAspectRatioPreset.original,
              lockAspectRatio: false),
          iosUiSettings:
              IOSUiSettings(minimumAspectRatio: 1.0, title: 'Cropper'));
    });
  }
}
