import 'dart:async';
import 'package:websutility_unitedac/Helper/String.dart';
import 'package:websutility_unitedac/Provider/UserProvider.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../Helper/ApiBaseHelper.dart';
import '../Model/Section_Model.dart';
import '../repository/TechnicianListRepository.dart';
import '../repository/productListRespository.dart';
import '../Screen/Language/languageSettings.dart';
import '../widgets/networkAvailablity.dart';
import '../widgets/snackbar.dart';
import 'Favourite/FavoriteProvider.dart';

enum ProductListProviderStatus {
  initial,
  inProgress,
  isSuccsess,
  isFailure,
}

class ProductListProvider extends ChangeNotifier {
  // ======================= parameter for List Product ================

  var productListParameter = {};

  setProductListParameter(value) {
    productListParameter = value;
    notifyListeners();
  }

  setTechnicianListParameter(value) {
    productListParameter = value;
    notifyListeners();
  }

  // ======================= parameter for List Product ================

  var sectionListParameter = {};

  setSectionListParameter(value) {
    sectionListParameter = value;
    notifyListeners();
  }

  changeStatus(ProductListProviderStatus status) {
    notifyListeners();
  }

  //Technicians
  Future<Map<String, dynamic>> getTechnicianList() async {
    try {
      changeStatus(ProductListProviderStatus.inProgress);

      var result =
      await TechnicianListRepository.getList(parameter: productListParameter);
      print("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!");
      print("58 productListProvider.dart, getTechnicianList, Line 56, result : ${result}");
      return result;
    } catch (e) {
      return {};
    }
  }

  // Product List call
  Future<Map<String, dynamic>> getProductList() async {
    try {
      changeStatus(ProductListProviderStatus.inProgress);

      var result =
          await ProductListRepository.getList(parameter: productListParameter);
      print("--- 50 , ------ productListProvider.dart , --- result : ${result}");
      return result;
    } catch (e) {
      return {};
    }
  }

  // Product List call
  Future<Map<String, dynamic>> getSectionList() async {
    try {
      changeStatus(ProductListProviderStatus.inProgress);
      var result = await ProductListRepository.getSection(
          parameter: sectionListParameter);
      return result;
    } catch (e) {
      return {};
    }
  }

  removeFav(
    int index,
    BuildContext context,
    SectionModel? sectionModel,
    Function updateNow,
  ) async {
    isNetworkAvail = await isNetworkAvailable();
    if (isNetworkAvail) {
      try {
        sectionModel!.productList![index].isFavLoading = true;
        updateNow();

        var parameter = {
          // USER_ID: context.read<UserProvider>().userId,
          PRODUCT_ID: sectionModel.productList![index].id
        };
        ApiBaseHelper().postAPICall(removeFavApi, parameter).then((getdata) {
          bool error = getdata['error'];
          String? msg = getdata['message'];
          if (!error) {
            sectionModel.productList![index].isFav = '0';

            context.read<FavoriteProvider>().removeFavItem(
                sectionModel.productList![index].prVarientList![0].id!);
            setSnackbar(msg!, context);
          } else {
            setSnackbar(msg!, context);
          }

          sectionModel.productList![index].isFavLoading = false;
          updateNow();
        }, onError: (error) {
          setSnackbar(error.toString(), context);
        });
      } on TimeoutException catch (_) {
        setSnackbar(getTranslated(context, 'somethingMSg'), context);
      }
    } else {
      isNetworkAvail = false;
      updateNow();
    }
  }
}
