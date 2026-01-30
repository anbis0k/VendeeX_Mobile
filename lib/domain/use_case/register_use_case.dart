import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/data/mapper/remote_mappers.dart';
import 'package:vendeex_mobile_app/data/response/verify_response.dart';
import 'package:vendeex_mobile_app/domain/model/register_user.dart';
import 'package:vendeex_mobile_app/domain/model/verify_code.dart';
import 'package:vendeex_mobile_app/domain/repository/repository.dart';
import 'package:vendeex_mobile_app/domain/use_case/save_tokens_use_case.dart';

abstract class RegisterUseCase {
  Future<AppResult> execute(RegisterUser registerUser);
}

class RegisterRequest implements RegisterUseCase {
  final Repository repository;

  RegisterRequest(this.repository);

  @override
  Future<AppResult> execute(RegisterUser registerUser) async {
    final response = await repository.register(registerUser);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
