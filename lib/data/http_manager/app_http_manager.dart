import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:vendeex_mobile_app/core/contants.dart';
import 'package:vendeex_mobile_app/data/http_manager/http_manager.dart';
import 'package:vendeex_mobile_app/data/storage/storage.dart';
import 'package:vendeex_mobile_app/di/service_locator.dart';
import 'package:vendeex_mobile_app/domain/exceptions/app_exceptions.dart';
import 'package:vendeex_mobile_app/domain/model/errors_model.dart';

const timeout = Duration(seconds: 10);

class AppHttpManager implements HttpManager {
  static final storage = serviceLocator<Storage>();

  @override
  Future get(
      {required String url,
        required Map<String, dynamic> query,
        Map<String, String>? headers}) async {
    try {
      var _headers = await _headerBuilder(headers);
      print('Api Get request url $url, with $query');
      final response = await Dio().get(
        _queryBuilder(url, query),
        options: Options(
          contentType: Headers.jsonContentType,
          headers: _headers,
          responseType: ResponseType.json,
          sendTimeout: 10000,
          receiveTimeout: 10000,
        ),
      );
      return _returnResponseDio(response);
    } on DioError catch (e) {
      if (e.response != null) {
        _returnResponseDio(e.response!);
      } else {
        print(e.message);
        throw NetworkException();
      }
    }
  }

  @override
  Future post(
      {required String url,
        required Map body,
        Map<String, dynamic>? query,
        Map<String, String>? headers}) async {
    try {
      var _headers = await _headerBuilder(headers);
      print('Api Post request url $url, with $body');
      final response = await Dio().post(
        _queryBuilder(url, query),
        data: body != null ? body : null,
        options: Options(
          contentType: Headers.jsonContentType,
          headers: _headers,
          responseType: ResponseType.json,
          sendTimeout: 10000,
          receiveTimeout: 10000,
        ),
      );
      return _returnResponseDio(response);
    } on DioError catch (e) {
      if (e.response != null) {
        _returnResponseDio(e.response!);
      } else {
        print(e.message);
        throw NetworkException();
      }
    }
  }

  @override
  Future<dynamic> postAvatar(
      {required String url,
        required FormData  body,
        Map<String, dynamic>? query,
         Map<String, String>? headers}) async {
    try {
      var _headers = await _headerBuilder(headers, isFile: true);
     // print('Api Post request url $url, with ${utf8.decode(await body.readAsBytes())}');
      final response = await Dio().post(
        _queryBuilder(url, query),
        data:  body != null ? body : null,
        options: Options(
          headers: _headers,
          contentType: Headers.formUrlEncodedContentType,
        ),
      );
      return _returnResponseDio(response);
    } on DioError catch (e) {
      if (e.response != null) {
        _returnResponseDio(e.response!);
      } else {
        print(e.message);
        throw NetworkException();
      }
    }
  }

  @override
  Future<dynamic> put(
      {required String url,
        required Map body,
        Map<String, dynamic>? query,
        Map<String, String>? headers}) async {
    try {
      var _headers = await _headerBuilder(headers);
      print('Api Put request url $url, with $body');
      final response = await Dio().put(
        _queryBuilder(url, query),
        data:  body,
        options: Options(
          contentType: Headers.jsonContentType,
          headers: _headers,
          responseType: ResponseType.json,
          sendTimeout: 10000,
          receiveTimeout: 10000,
        ),
      );
      return _returnResponseDio(response);
    } on DioError catch (e) {
      if (e.response != null) {
        _returnResponseDio(e.response!);
      } else {
        print(e.message);
        throw NetworkException();
      }
    }
  }

  @override
  Future<dynamic> delete(
      {required String url,
        required Map<String, dynamic> query,
        Map<String, String>? headers}) async {
    var _headers = await _headerBuilder(headers);
    try {
      print('Api Delete request url $url');
      final response = await Dio().delete(
        _queryBuilder(url, query),
        options: Options(
          contentType: Headers.jsonContentType,
          headers: _headers,
          responseType: ResponseType.json,
          sendTimeout: 10000,
          receiveTimeout: 10000,
        ),
      );
      return _returnResponseDio(response);
    } on DioError catch (e) {
      if (e.response != null) {
        _returnResponseDio(e.response!);
      } else {
        print(e.message);
        throw NetworkException();
      }
    }
  }

  Future<Map<String, String>> _headerBuilder(
      Map<String, String>? headers,{bool isFile = false}) async {
    final headers = Map<String, String>();
    headers[HttpHeaders.acceptCharsetHeader] = !isFile?'application/json':"multipart/form-data";
    //headers[HttpHeaders.connectionHeader] = 'close';
    //headers[HttpHeaders.acceptLanguageHeader] = storage.getLanguage()??Constants.app_lang;
    String? token = storage.getAccessToken();
    if (token != null) {
      headers[HttpHeaders.authorizationHeader] = token;
    }
    if (headers != null && headers.isNotEmpty) {
      headers.forEach((key, value) {
        headers[key] = value;
      });
    }
    return headers;
  }

  String _queryBuilder(String path, Map<String, dynamic>? query) {
    final buffer = StringBuffer();
    buffer.write(Constants.server_url + path);
    if (query != null) {
      if (query.isNotEmpty) {
        buffer.write('?');
      }
      query.forEach((key, value) {
        buffer.write('$key=$value&');
      });
    }
    return buffer.toString();
  }

  dynamic _returnResponse(http.Response response) {
    final responseJson = json.decode(response.body.toString());
    if (response.statusCode >= 200 && response.statusCode <= 299) {
      print('Api response success with $responseJson');
      return responseJson;
    }
    switch (response.statusCode) {
      case 400:
        {
          final errors = ErrorsModel.fromJson(responseJson);
          String message = "Bad request";
          if (errors != null && errors.error!.isNotEmpty) {
            message = errors.error!;
          }
          throw BadRequestException(message);
        }
      case 401:
      case 403:
        throw UnauthorisedException("Invalid token");
      case 500:
      default:
        {
          final errors = ErrorsModel.fromJson(responseJson);
          String message = "Bad request";
          if (errors != null && errors.error!.isNotEmpty) {
            message = errors.error!;
          }
          throw FetchDataException(
              message);
        }
    }
  }

  dynamic _returnResponseDio(Response response) {
    final responseJson = response.data;
    if (response.statusCode! >= 200 && response.statusCode! <= 299) {
      print('Api response success with $responseJson');
      return responseJson;
    }
    switch (response.statusCode) {
      case 400:
        {
          final errors = ErrorsModel.fromJson(responseJson);
          String message = "Bad request";
          if (errors != null && errors.message!.isNotEmpty) {
            message = errors.message!;
          }
          throw BadRequestException(message, "", response.statusCode);
        }
      case 401:
      case 403:
        throw UnauthorisedException("Unauthorised", "", response.statusCode);
      case 500:
      default:
      {
        final errors = ErrorsModel.fromJson(responseJson);
        String message = 'Error occured while communication with Server with StatusCode : ${response.statusCode}';
        if (errors != null && errors.message!.isNotEmpty) {
          message = errors.message!;
        }
        throw FetchDataException(
            message);
      }
    }
  }
}
