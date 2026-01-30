import 'dart:io';

class ImageObject {
  String? urlAssets;
  File? imgFile;
  String? oldUrlAssets;

  ImageObject(
      {this.urlAssets = 'assets/placeholder_image.svg',
      this.imgFile,
      this.oldUrlAssets}); //

}
