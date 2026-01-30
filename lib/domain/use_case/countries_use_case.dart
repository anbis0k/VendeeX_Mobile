
import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/domain/model/sign_in.dart';
import 'package:vendeex_mobile_app/domain/repository/repository.dart';


abstract class CountriesUseCase {
  Future<AppResult> execute();
}

class CountriesRequest implements CountriesUseCase {
  final Repository repository;

  CountriesRequest(this.repository);

  @override
  Future<AppResult> execute() async {
    final response = await repository.countriesList();
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}


