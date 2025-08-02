import 'package:websutility_unitedac/Helper/Color.dart';
import 'package:websutility_unitedac/Screen/Language/languageSettings.dart';
import 'package:websutility_unitedac/Screen/ProductList&SectionView/ProductList.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../../Helper/Constant.dart';
import '../../../Provider/homePageProvider.dart';
import '../../../widgets/desing.dart';
import '../../Language/languageSettings.dart';
import '../../SubCategory/SubCategory.dart';

class HorizontalCategoryList extends StatelessWidget {
  const HorizontalCategoryList({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double DW = MediaQuery.of(context).size.width;
    print(")))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))");
    return Consumer<HomePageProvider>(
      builder: (context, categoryData, child) {
        print("23 >>>>>>------horixontalCategory.dart, --------- categoryData.catList : ${categoryData.catList.length}");
        return categoryData.catLoading
            ? SizedBox(
          width: double.infinity,
          child: Shimmer.fromColors(
            baseColor: Theme.of(context).colorScheme.simmerBase,
            highlightColor: Theme.of(context).colorScheme.simmerHigh,
            child: catLoading(context),
          ),
        )
            : categoryData.catList.isEmpty
            ? Center(
            child: Text(
                getTranslated(context, 'CAT_IS_NOT_AVAILABLE_LBL'))
        )
        : Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: EdgeInsets.fromLTRB(getTranslated(context, 'CurrentLanguage') == 'English' ? 10 : 0, 0, 10, 0),
                child: Text(getTranslated(context, 'Our Services'),
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    fontFamily: 'ubuntu',
                    color: Theme.of(context).colorScheme.black,
                    fontWeight: FontWeight.w600,
                    fontSize: textFontSize23,
                  ),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,),
              ),

              Container(
                alignment: Alignment.center,
                margin: EdgeInsets.fromLTRB(0, 10, 0, 0),
                width: DW * 0.95,
                child: Row(
                  children: [
                    categoryData.catList.length > 1 ? Container(
                      width: categoryData.catList.length > 2 ? (DW * 0.92) /2 : (DW * 0.92),
                      height: categoryData.catList.length > 2 ? (DW * 0.92) /1.8 : (DW * 0.92) / 1.4,
                      padding: EdgeInsets.all(10),
                      margin: EdgeInsets.fromLTRB(getTranslated(context, 'CurrentLanguage') == 'English' ?
                      0: 5, 0, getTranslated(context, 'CurrentLanguage') == 'English' ? 5 : 0, 0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(circularBorderRadius10),
                        color: Theme.of(context).colorScheme.white,
                      ),
                      child: GestureDetector(
                        onTap: () async {
                          if (categoryData.catList[1].subList ==
                              null ||
                              categoryData.catList[1].subList!.isEmpty) {
                            await Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (context) => ProductList(
                                  name: getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[1].name :
                                  categoryData.catList[1].motherTongue == null ? "" :
                                  categoryData.catList[1].motherTongue,
                                  id: categoryData.catList[1].id,
                                  tag: false,
                                  fromSeller: false,
                                ),
                              ),
                            );
                          } else {
                            await Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (context) => SubCategory(
                                  title:
                                  getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[1].name! :
                                  categoryData.catList[1].motherTongue == null ? "" :
                                  categoryData.catList[1].motherTongue!,
                                  subList:
                                  categoryData.catList[1].subList,
                                ),
                              ),
                            );
                          }
                        },
                        child:Padding(
                          padding: EdgeInsets.all(10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    circularBorderRadius10),
                                child: DesignConfiguration
                                    .getCacheNotworkImage(
                                  boxFit: BoxFit.cover,
                                  context: context,
                                  heightvalue: categoryData.catList.length > 2 ? 110.0 : 120,
                                  widthvalue: categoryData.catList.length > 2 ? 110.0 : (DW * 0.92),
                                  placeHolderSize: 50,
                                  imageurlString:
                                  categoryData.catList[1].image!,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: SizedBox(
                                  width: (DW * 0.88)/2,
                                  child:
                                  Text(getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[1].name! :
                                  categoryData.catList[1].motherTongue == null ? "" :
                                  categoryData.catList[1].motherTongue!,
                                    maxLines: 2,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall!
                                        .copyWith(
                                      fontFamily: 'ubuntu',
                                      color: Theme.of(context)
                                          .colorScheme
                                          .fontColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: textFontSize14,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ) : SizedBox.shrink(),

                    categoryData.catList.length > 2 ? Container(
                      width: (DW * 0.92) /2,
                      height: (DW * 0.92) /1.8,
                      padding: EdgeInsets.all(8),
                      margin: EdgeInsets.fromLTRB(getTranslated(context, 'CurrentLanguage') == 'English' ?
                      5: 0, 0, getTranslated(context, 'CurrentLanguage') == 'English' ?
                      0:5, 0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(circularBorderRadius10),
                        color: Theme.of(context).colorScheme.white,
                      ),
                      child: GestureDetector(
                        onTap: () async {
                          if (categoryData.catList[2].subList ==
                              null ||
                              categoryData
                                  .catList[2].subList!.isEmpty) {
                            await Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (context) => ProductList(
                                  name: getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[2].name :
                                  categoryData.catList[2].motherTongue == null ? "" :
                                  categoryData.catList[2].motherTongue,
                                  id: categoryData.catList[2].id,
                                  tag: false,
                                  fromSeller: false,
                                ),
                              ),
                            );
                          } else {
                            await Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (context) => SubCategory(
                                  title:
                                  getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[2].name! :
                                  categoryData.catList[2].motherTongue == null ? "" :
                                  categoryData.catList[2].motherTongue!,
                                  subList:
                                  categoryData.catList[2].subList,
                                ),
                              ),
                            );
                          }
                        },
                        child:Padding(
                          padding: EdgeInsets.all(10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    circularBorderRadius10),
                                child: DesignConfiguration
                                    .getCacheNotworkImage(
                                  boxFit: BoxFit.cover,
                                  context: context,
                                  heightvalue: 110.0,
                                  widthvalue: 110.0,
                                  placeHolderSize: 50,
                                  imageurlString:
                                  categoryData.catList[2].image!,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 8, bottom: 0),
                                child: SizedBox(
                                  width: (DW * 0.88)/2,
                                  child:
                                  Text(getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[2].name! :
                                  categoryData.catList[2].motherTongue == null ? "" :
                                  categoryData.catList[2].motherTongue!,
                                    maxLines: 2,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall!
                                        .copyWith(
                                      fontFamily: 'ubuntu',
                                      color: Theme.of(context)
                                          .colorScheme
                                          .fontColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: textFontSize14,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ) : SizedBox.shrink(),
                  ],
                ),
              ),

              Container(
                alignment: Alignment.center,
                margin: EdgeInsets.fromLTRB(0, 10, 0, 0),
                width: DW * 0.95,
                child: Row(
                  children: [
                    categoryData.catList.length > 3 ? Container(
                      width: categoryData.catList.length > 4 ? (DW * 0.92) /2 : (DW * 0.92),
                      height: categoryData.catList.length > 4 ? (DW * 0.92) /1.8 : (DW * 0.92) / 1.4,
                      padding: EdgeInsets.all(10),
                      margin: EdgeInsets.fromLTRB(getTranslated(context, 'CurrentLanguage') == 'English' ?
                      0: 5, 0, getTranslated(context, 'CurrentLanguage') == 'English' ? 5 : 0, 0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(circularBorderRadius10),
                        color: Theme.of(context).colorScheme.white,
                      ),
                      child: GestureDetector(
                        onTap: () async {
                          if (categoryData.catList[3].subList ==
                              null ||
                              categoryData.catList[3].subList!.isEmpty) {
                            await Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (context) => ProductList(
                                  name: getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[3].name :
                                  categoryData.catList[3].motherTongue == null ? "" :
                                  categoryData.catList[3].motherTongue,
                                  id: categoryData.catList[3].id,
                                  tag: false,
                                  fromSeller: false,
                                ),
                              ),
                            );
                          } else {
                            await Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (context) => SubCategory(
                                  title:
                                  getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[3].name! :
                                  categoryData.catList[3].motherTongue == null ? "" :
                                  categoryData.catList[3].motherTongue!,
                                  subList:
                                  categoryData.catList[3].subList,
                                ),
                              ),
                            );
                          }
                        },
                        child:Padding(
                          padding: EdgeInsets.all(10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    circularBorderRadius10),
                                child: DesignConfiguration
                                    .getCacheNotworkImage(
                                  boxFit: BoxFit.cover,
                                  context: context,
                                  heightvalue: categoryData.catList.length > 4 ? 110.0 : 170,
                                  widthvalue: categoryData.catList.length > 4 ? 110.0 : (DW * 0.45),
                                  placeHolderSize: 50,
                                  imageurlString:
                                  categoryData.catList[3].image!,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: SizedBox(
                                  width: (DW * 0.88)/2,
                                  child:
                                  Text(getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[3].name! :
                                  categoryData.catList[3].motherTongue == null ? "" :
                                  categoryData.catList[3].motherTongue!,
                                    maxLines: 2,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall!
                                        .copyWith(
                                      fontFamily: 'ubuntu',
                                      color: Theme.of(context)
                                          .colorScheme
                                          .fontColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: textFontSize14,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ) : SizedBox.shrink(),

                    categoryData.catList.length > 4 ? Container(
                      width: (DW * 0.92) /2,
                      height: (DW * 0.92) /1.8,
                      padding: EdgeInsets.all(8),
                      margin: EdgeInsets.fromLTRB(getTranslated(context, 'CurrentLanguage') == 'English' ?
                      5: 0, 0, getTranslated(context, 'CurrentLanguage') == 'English' ?
                      0:5, 0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(circularBorderRadius10),
                        color: Theme.of(context).colorScheme.white,
                      ),
                      child: GestureDetector(
                        onTap: () async {
                          if (categoryData.catList[4].subList ==
                              null ||
                              categoryData
                                  .catList[4].subList!.isEmpty) {
                            await Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (context) => ProductList(
                                  name: getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[4].name :
                                  categoryData.catList[4].motherTongue == null ? "" :
                                  categoryData.catList[4].motherTongue,
                                  id: categoryData.catList[4].id,
                                  tag: false,
                                  fromSeller: false,
                                ),
                              ),
                            );
                          } else {
                            await Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (context) => SubCategory(
                                  title:
                                  getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[4].name! :
                                  categoryData.catList[4].motherTongue == null ? "" :
                                  categoryData.catList[4].motherTongue!,
                                  subList:
                                  categoryData.catList[4].subList,
                                ),
                              ),
                            );
                          }
                        },
                        child:Padding(
                          padding: EdgeInsets.all(10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    circularBorderRadius10),
                                child: DesignConfiguration
                                    .getCacheNotworkImage(
                                  boxFit: BoxFit.cover,
                                  context: context,
                                  heightvalue: 110.0,
                                  widthvalue: 110.0,
                                  placeHolderSize: 50,
                                  imageurlString:
                                  categoryData.catList[4].image!,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 8, bottom: 0),
                                child: SizedBox(
                                  width: (DW * 0.88)/2,
                                  child:
                                  Text(getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[4].name! :
                                  categoryData.catList[4].motherTongue == null ? "" :
                                  categoryData.catList[4].motherTongue!,
                                    maxLines: 2,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall!
                                        .copyWith(
                                      fontFamily: 'ubuntu',
                                      color: Theme.of(context)
                                          .colorScheme
                                          .fontColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: textFontSize14,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ) : SizedBox.shrink(),
                  ],
                ),
              ),
              Container(
                alignment: Alignment.center,
                margin: EdgeInsets.fromLTRB(0, 10, 0, 0),
                width: DW * 0.95,
                child: Row(
                  children: [
                    categoryData.catList.length > 5 ? Container(
                      width: categoryData.catList.length > 5 ? (DW * 0.92) /2 : (DW * 0.92),
                      height: categoryData.catList.length > 5 ? (DW * 0.92) /1.8 : (DW * 0.92) / 1.4,
                      padding: EdgeInsets.all(10),
                      margin: EdgeInsets.fromLTRB(getTranslated(context, 'CurrentLanguage') == 'English' ?
                      0: 5, 0, getTranslated(context, 'CurrentLanguage') == 'English' ? 5 : 0, 0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(circularBorderRadius10),
                        color: Theme.of(context).colorScheme.white,
                      ),
                      child: GestureDetector(
                        onTap: () async {
                          if (categoryData.catList[5].subList ==
                              null ||
                              categoryData.catList[5].subList!.isEmpty) {
                            await Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (context) => ProductList(
                                  name: getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[5].name :
                                  categoryData.catList[5].motherTongue == null ? "" :
                                  categoryData.catList[5].motherTongue,
                                  id: categoryData.catList[5].id,
                                  tag: false,
                                  fromSeller: false,
                                ),
                              ),
                            );
                          } else {
                            await Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (context) => SubCategory(
                                  title:
                                  getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[5].name! :
                                  categoryData.catList[5].motherTongue == null ? "" :
                                  categoryData.catList[5].motherTongue!,
                                  subList:
                                  categoryData.catList[5].subList,
                                ),
                              ),
                            );
                          }
                        },
                        child:Padding(
                          padding: EdgeInsets.all(10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    circularBorderRadius10),
                                child: DesignConfiguration
                                    .getCacheNotworkImage(
                                  boxFit: BoxFit.cover,
                                  context: context,
                                  heightvalue: categoryData.catList.length > 5 ? 110.0 : 170,
                                  widthvalue: categoryData.catList.length > 5 ? 110.0 : (DW * 0.45),
                                  placeHolderSize: 50,
                                  imageurlString:
                                  categoryData.catList[3].image!,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: SizedBox(
                                  width: (DW * 0.88)/2,
                                  child:
                                  Text(getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[5].name! :
                                  categoryData.catList[5].motherTongue == null ? "" :
                                  categoryData.catList[5].motherTongue!,
                                    maxLines: 2,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall!
                                        .copyWith(
                                      fontFamily: 'ubuntu',
                                      color: Theme.of(context)
                                          .colorScheme
                                          .fontColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: textFontSize14,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ) : SizedBox.shrink(),

                    categoryData.catList.length > 6 ? Container(
                      width: (DW * 0.92) /2,
                      height: (DW * 0.92) /1.8,
                      padding: EdgeInsets.all(8),
                      margin: EdgeInsets.fromLTRB(getTranslated(context, 'CurrentLanguage') == 'English' ?
                      5: 0, 0, getTranslated(context, 'CurrentLanguage') == 'English' ?
                      0:5, 0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(circularBorderRadius10),
                        color: Theme.of(context).colorScheme.white,
                      ),
                      child: GestureDetector(
                        onTap: () async {
                          if (categoryData.catList[6].subList ==
                              null ||
                              categoryData
                                  .catList[6].subList!.isEmpty) {
                            await Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (context) => ProductList(
                                  name: getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[6].name :
                                  categoryData.catList[6].motherTongue == null ? "" :
                                  categoryData.catList[6].motherTongue,
                                  id: categoryData.catList[6].id,
                                  tag: false,
                                  fromSeller: false,
                                ),
                              ),
                            );
                          } else {
                            await Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (context) => SubCategory(
                                  title:
                                  getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[6].name! :
                                  categoryData.catList[6].motherTongue == null ? "" :
                                  categoryData.catList[6].motherTongue!,
                                  subList:
                                  categoryData.catList[6].subList,
                                ),
                              ),
                            );
                          }
                        },
                        child:Padding(
                          padding: EdgeInsets.all(10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    circularBorderRadius10),
                                child: DesignConfiguration
                                    .getCacheNotworkImage(
                                  boxFit: BoxFit.cover,
                                  context: context,
                                  heightvalue: 110.0,
                                  widthvalue: 110.0,
                                  placeHolderSize: 50,
                                  imageurlString:
                                  categoryData.catList[6].image!,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 8, bottom: 0),
                                child: SizedBox(
                                  width: (DW * 0.88)/2,
                                  child:
                                  Text(getTranslated(context, 'CurrentLanguage') == 'English' ?
                                  categoryData.catList[6].name! :
                                  categoryData.catList[6].motherTongue == null ? "" :
                                  categoryData.catList[6].motherTongue!,
                                    maxLines: 2,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall!
                                        .copyWith(
                                      fontFamily: 'ubuntu',
                                      color: Theme.of(context)
                                          .colorScheme
                                          .fontColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: textFontSize14,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ) : SizedBox.shrink(),
                  ],
                ),
              ),
              SizedBox(height: 20,),

            ],
          ),

        );
      },
    );
  }

  static Widget catLoading(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
                  .map(
                    (_) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.white,
                    shape: BoxShape.rectangle,
                  ),
                  width: 70.0,
                  height: 105,
                ),
              )
                  .toList(),
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
          width: double.infinity,
          height: 18.0,
          color: Theme.of(context).colorScheme.white,
        ),
      ],
    );
  }
}
