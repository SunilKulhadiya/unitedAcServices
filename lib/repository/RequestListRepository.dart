import 'dart:core';
import 'package:websutility_unitedac/Helper/ApiBaseHelper.dart';
import '../Helper/Constant.dart';
import '../Helper/String.dart';

class RequestListRepository {
  // get data for product list
  static Future<Map<String, dynamic>> getList({
    required var parameter,
  }) async {
    try {
      var responseData =
      await ApiBaseHelper().postAPICall(fetchOrderApi, parameter);
      print("--- 14 , ------ RequestListRepository.dart , --- responseData : ${responseData}");

      return responseData;
    } on Exception catch (e) {
      throw ApiException('$errorMesaage${e.toString()}');
    }
  }

  // get data for section list
  static Future<Map<String, dynamic>> getSection({
    required var parameter,
  }) async {
    try {
      var responseData =
      await ApiBaseHelper().postAPICall(getSectionApi, parameter);

      return responseData;
    } on Exception catch (e) {
      throw ApiException('$errorMesaage${e.toString()}');
    }
  }
}
