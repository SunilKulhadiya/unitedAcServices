import 'dart:core';
import 'package:websutility_unitedac/Helper/ApiBaseHelper.dart';
import '../Helper/Constant.dart';
import '../Helper/String.dart';

class ProductListRepository {
  // get data for product list
  static Future<Map<String, dynamic>> getList({
    required var parameter,
  }) async {
    try {
      print("--- 12 , ------ productListRepository.dart , --- parameter : ${parameter}");
      var responseData =
          await ApiBaseHelper().postAPICall(getProductApi, parameter);
      print("--- 15 , ------ productListRepository.dart , --- responseData : ${responseData}");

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

  static Future<Map<String, dynamic>> getRequestBookings({
    required var parameter,
  }) async {
    try {
      var responseData =
      await ApiBaseHelper().postAPICall(fetchOrderApi, parameter);

      return responseData;
    } on Exception catch (e) {
      throw ApiException('$errorMesaage${e.toString()}');
    }
  }

}
