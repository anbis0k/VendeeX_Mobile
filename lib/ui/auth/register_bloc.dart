import 'dart:collection';

import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/core/app_state.dart';
import 'package:vendeex_mobile_app/core/bloc.dart';
import 'package:vendeex_mobile_app/data/response/register_response.dart';
import 'package:vendeex_mobile_app/domain/model/register_user.dart';
import 'package:vendeex_mobile_app/domain/use_case/countries_use_case.dart';
import 'package:vendeex_mobile_app/domain/use_case/register_use_case.dart';

abstract class RegisterState extends AppState {}

class RequestRegister extends RegisterState {
  //RegisterResponse  registerResponse;

  RequestRegister();
}
class Countries extends RegisterState {
  HashMap<String,dynamic> countries;
  Countries(this.countries);
}
class RegisterBloc extends Bloc {

  final RegisterUseCase _registerUseCase;
  final CountriesUseCase _countriesUseCase;
  RegisterBloc(this._registerUseCase, this._countriesUseCase);

  responseRegister(RegisterResponse registerResponse){
    streamController.sink
        .add(RequestRegister());
  }
  void loading() {
    streamController.add(Loading());
  }

  void hideLoading() {
    streamController.add(Success());
  }
  void register(RegisterUser registerUser) async{
    streamController.add(Loading());
    final response = await _registerUseCase.execute(registerUser);
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink
            .add(RequestRegister());
        break;
      case Status.FAILURE:
        streamController.sink.add(Failure(response.message));
        break;
    }
  }
  void countries()  async{
    streamController.add(Loading());
    final response = await _countriesUseCase.execute();
    switch (response.status) {
      case Status.SUCCESS:
        streamController.sink.add(Countries(HashMap.from(response.data)));
        break;
      case Status.FAILURE:
        streamController.sink
            .add(Failure(response.message, response.codeError));
        break;
    }
  }
}
