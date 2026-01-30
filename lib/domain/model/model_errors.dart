import 'package:vendeex_mobile_app/domain/model/errors_model.dart';

class ModelErrors {
  ErrorsModel? errors;

  ModelErrors({this.errors});

  factory ModelErrors.fromJson(Map<String, dynamic> json) {
    return ModelErrors(
      errors:
          json['errors'] != null ? ErrorsModel.fromJson(json['errors']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.errors != null) {
      data['errors'] = this.errors!.toJson();
    }
    return data;
  }
}
