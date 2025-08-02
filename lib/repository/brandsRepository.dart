import 'package:websutility_unitedac/Helper/ApiBaseHelper.dart';
import 'package:websutility_unitedac/Helper/Constant.dart';
import 'package:websutility_unitedac/Helper/String.dart';
import 'package:websutility_unitedac/Model/brandModel.dart';

class BrandsRepository {
  Future<List<BrandData>> getAllBrands() async {
    try {
      var responseData = await ApiBaseHelper().postAPICall(getBrandsApi, {});
      return responseData['data']
          .map<BrandData>((e) => BrandData.fromJson(e))
          .toList();
    } on Exception catch (e) {
      throw ApiException('$errorMesaage${e.toString()}');
    }
  }
}
