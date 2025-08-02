import 'dart:core';
import 'package:websutility_unitedac/Helper/ApiBaseHelper.dart';
import '../Helper/Constant.dart';
import '../Helper/String.dart';

class TechnicianListRepository {
  // get data for product list
  static Future<Map<String, dynamic>> getList({
    required var parameter,
  }) async {
    print("{{{{{{{{{{{{{{{{{{{{{{{{{{ productListRespository.dart, parameter : ${parameter}");
    try {
      var responseData =
      await ApiBaseHelper().postAPICall(getTechniciansApi, parameter);
      print("{{{{{{{{{{{{{{{{{{{{{{{{{{ productListRespository.dart, responseData : ${responseData}");
      return responseData;
    } on Exception catch (e) {
      throw ApiException('$errorMesaage${e.toString()}');
    }
  }

// get data for section list
}
