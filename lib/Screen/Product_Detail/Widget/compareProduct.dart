import 'package:websutility_unitedac/Helper/Color.dart';
import 'package:websutility_unitedac/Helper/routes.dart';
import 'package:websutility_unitedac/Model/Section_Model.dart';
import 'package:websutility_unitedac/Provider/productDetailProvider.dart';
import 'package:websutility_unitedac/Screen/Language/languageSettings.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CompareProduct extends StatelessWidget {
  Product? model;
  CompareProduct({Key? key, this.model}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      
      elevation: 0,
      child: InkWell(
        onTap: () {
          if (context.read<ProductDetailProvider>().compareList.length > 0 &&
              context
                  .read<ProductDetailProvider>()
                  .compareList
                  .contains(model)) {
            Routes.navigateToCompareListScreen(context);
          } else {
            context.read<ProductDetailProvider>().addCompareList(model!);
            Routes.navigateToCompareListScreen(context);
          }
        },
        child: ListTile(
                //contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(
                  getTranslated(context, 'COMPARE_PRO'),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.fontColor,
                  ),
                ),
                trailing:  Icon(Icons.keyboard_arrow_right, color: Theme.of(context).colorScheme.primary,),
              ),
            
        // Padding(
        //   padding: const EdgeInsetsDirectional.only(
        //     bottom: 8.0,
        //     top: 8.0,
        //     start: 8.0,
        //   ),
        //   child: Row(
        //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //     children: [
        //       Text(
        //         getTranslated(context, 'COMPARE_PRO'),
        //         style: TextStyle(
        //           color: Theme.of(context).colorScheme.black,
        //           fontWeight: FontWeight.w500,
        //           fontFamily: 'Ubuntu',
        //           fontStyle: FontStyle.normal,
        //           fontSize: textFontSize16,
        //         ),
        //       ),
        //       Icon(
        //         Icons.keyboard_arrow_right,
        //         size: 30,
        //         color: Theme.of(context).colorScheme.black,
        //       ),
        //     ],
        //   ),
        // ),
      ),
    );
  }
}
