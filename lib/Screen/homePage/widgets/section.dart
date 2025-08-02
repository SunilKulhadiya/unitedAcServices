import 'dart:io';

import 'package:websutility_unitedac/Helper/Color.dart';
import 'package:websutility_unitedac/Helper/Constant.dart';
import 'package:websutility_unitedac/Model/Model.dart';
import 'package:websutility_unitedac/Model/Section_Model.dart';
import 'package:websutility_unitedac/Provider/homePageProvider.dart';
import 'package:websutility_unitedac/Screen/Product_Detail/productDetail.dart';
import 'package:websutility_unitedac/Screen/ProductList&SectionView/ProductList.dart';
import 'package:websutility_unitedac/Screen/ProductList&SectionView/SectionList.dart';
import 'package:websutility_unitedac/Screen/SubCategory/SubCategory.dart';
import 'package:websutility_unitedac/Screen/homePage/widgets/offerImage.dart';
import 'package:websutility_unitedac/Screen/homePage/widgets/singleProductContainer.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../AdService/AdService.dart';
import '../../../Helper/String.dart';
import '../../Language/languageSettings.dart';

class Section extends StatefulWidget {
  final String SysCurrency;
  final String CategoryId;
  final AdHelper adHelpeR;

  const Section({
    required this.SysCurrency,
    required this.CategoryId,
    required this.adHelpeR,
    Key? key,
  }) : super(key: key);

  @override
  _SectionState createState() => _SectionState();

  static sectionLoadingShimmer(BuildContext context) {
    return Column(
      children: [0, 1, 2, 3, 4]
          .map(
            (_) => Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 40),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.white,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(circularBorderRadius20),
                          topRight: Radius.circular(circularBorderRadius20),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 5),
                        width: double.infinity,
                        height: 18.0,
                        color: Theme.of(context).colorScheme.white,
                      ),
                      GridView.count(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        childAspectRatio: 1.0,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 5,
                        crossAxisSpacing: 5,
                        children: List.generate(
                          6,
                              (index) {
                            return Container(
                              width: double.infinity,
                              height: double.infinity,
                              color: Theme.of(context).colorScheme.white,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Shimmer.fromColors(
              baseColor: Theme.of(context).colorScheme.simmerBase,
              highlightColor: Theme.of(context).colorScheme.simmerHigh,
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                width: double.infinity,
                height: (deviceWidth! / 2),
                color: Theme.of(context).colorScheme.white,
              ),
            ),
          ],
        ),
      )
          .toList(),
    );

  }
}

class _SectionState extends State<Section> {

  @override
  Widget build(BuildContext context) {
    return Consumer<HomePageProvider>(builder: (context, value, child) {
      return value.secLoading
          ? SizedBox(
        width: double.infinity,
        child: Shimmer.fromColors(
          baseColor: Theme.of(context).colorScheme.simmerBase,
          highlightColor: Theme.of(context).colorScheme.simmerHigh,
          child: Section.sectionLoadingShimmer(context),
        ),
      )
          : value.sectionList.isEmpty
          ? Center(
          child: Text(
              getTranslated(context, 'SECTION_IS_NOT_AVAILABLE_LBL')))
          : ListView.builder(
        padding: const EdgeInsets.all(0),
        itemCount:
        context.read<HomePageProvider>().sectionList.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          print("--- 55 , section.dart , ----- section index : ${index} , ${context
              .read<HomePageProvider>()
              .sectionList[index]
              .title}");
          return SingleSection(
            index: index,
            from: 1,
            sectionTitle: getTranslated(context, 'CurrentLanguage') == 'English' ? context
                .read<HomePageProvider>()
                .sectionList[index]
                .title ??
                '' : context
                .read<HomePageProvider>()
                .sectionList[index]
                .motherTongue == null ? "" : context
                .read<HomePageProvider>()
                .sectionList[index]
                .motherTongue ?? '',
            sectionStyle: context
                .read<HomePageProvider>()
                .sectionList[index]
                .style ??
                '',
            sectionSubTitle: getTranslated(context, 'CurrentLanguage') == 'English' ?
            context.read<HomePageProvider>()
                .sectionList[index]
                .shortDesc ?? '' : context.read<HomePageProvider>()
                .sectionList[index]
                .shortDesc == null ? "" : context.read<HomePageProvider>()
                .sectionList[index]
                .shortDesc_MT ?? '',
            productList: context
                .read<HomePageProvider>()
                .sectionList[index]
                .productList ??
                [],
            wantToShowOfferImageBelowSection: true,
            SysCurrency: widget.SysCurrency,
            CatgoryId: widget.CategoryId,
            AdHelpeR: widget.adHelpeR,
          );
        },
      );
    });
  }


}


class SectionHeadingContainer extends StatelessWidget {
  final String title;
  final String subTitle;
  final int index;
  final List<Product> productList;

  const SectionHeadingContainer({
    Key? key,
    required this.title,
    required this.index,
    required this.subTitle,
    required this.productList,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        right: 15.0,
        top: 5.0,
        left: 15.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontStyle: FontStyle.normal,
              fontFamily: 'ubuntu',
              fontSize: textFontSize16,
              color: Theme.of(context).colorScheme.fontColor,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                flex: 3,
                child: Text(
                  subTitle,
                  style: TextStyle(
                      fontSize: textFontSize12,
                      fontFamily: 'ubuntu',
                      fontWeight: FontWeight.w400,
                      fontStyle: FontStyle.normal,
                      color: Theme.of(context).colorScheme.lightBlack),
                ),
              ),
              Flexible(
                flex: 1,
                child: GestureDetector(
                  child: Text(
                    getTranslated(context, 'Show All'),
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: Theme.of(context).colorScheme.fontColor,
                      fontSize: textFontSize12,
                      fontWeight: FontWeight.w400,
                      fontStyle: FontStyle.normal,
                      fontFamily: 'ubuntu',
                    ),
                  ),
                  onTap: () {
                    //sending copy of items to next page so that it's not removed on home page with bad filters
                    SectionModel model =
                    context.read<HomePageProvider>().sectionList[index];
                    final List<Product> newProductList = [];
                    newProductList.addAll(productList);
                    Navigator.push(
                      context,
                      CupertinoPageRoute(
                        builder: (context) => SectionList(
                          index: index,
                          section_model: model.copyWith(),
                          from: title ==
                              getTranslated(context, 'You might also like')
                              ? 2
                              : 1,
                          productList: newProductList,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const Divider(thickness: 1),
        ],
      ),
    );
  }
}

class SingleSection extends StatelessWidget {
  final int index;
  final String sectionTitle;
  final String sectionSubTitle;
  final String sectionStyle;
  final int from;
  final List<Product> productList;
  final bool wantToShowOfferImageBelowSection;
  final String SysCurrency;
  final String CatgoryId;
  final AdHelper AdHelpeR;

  const SingleSection({
    Key? key,
    required this.index,
    required this.productList,
    required this.from,
    required this.sectionTitle,
    required this.sectionSubTitle,
    required this.sectionStyle,
    required this.wantToShowOfferImageBelowSection,
    required this.SysCurrency,
    required this.CatgoryId,
    required this.AdHelpeR,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return productList.isNotEmpty
        ? Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SectionHeadingContainer(
                title: sectionTitle,
                index: index,
                subTitle: sectionSubTitle,
                productList: productList,
              ),
              SingleSectionContainer(
                index: index,
                productList: productList,
                sectionStyle: sectionStyle,
                catId: CatgoryId,
                systemCurrency: SysCurrency,
                AdHelperR: AdHelpeR,
              ),
            ],
          ),
        ),
        context.read<HomePageProvider>().offerImagesList.length > index &&
            wantToShowOfferImageBelowSection
            ? Padding(
          padding:
          const EdgeInsets.only(top: 20, right: 10, left: 10),
          child: OfferImage(
            offerImage: context
                .read<HomePageProvider>()
                .offerImagesList[index]
                .image!,
            onOfferClick: () {
              _onOfferImageClick(
                  context,
                  context
                      .read<HomePageProvider>()
                      .offerImagesList[index]);
            },
          ),
        ) :
        index == 0 ? (
        (Platform.isAndroid || Platform.isIOS) &&
            AdHelpeR.isBannerAdLoaded[3] == true ?
          Container(
            width: 0,
            height: 0,
            alignment: Alignment.center,
            margin: EdgeInsets.fromLTRB(0, 0, 0, 0),
            child: AdHelpeR.getBannerAdWidget(3),
          ) : SizedBox.shrink()
        ) : SizedBox.shrink(),
        index == 1 ? (
            (Platform.isAndroid || Platform.isIOS) &&
                AdHelpeR.isBannerAdLoaded[4] == true ?
            Container(
              width: 0,
              height: 0,
              alignment: Alignment.center,
              margin: EdgeInsets.fromLTRB(0, 0, 0, 0),
              child: AdHelpeR.getBannerAdWidget(4),
            ) : SizedBox.shrink()
        ) : SizedBox.shrink(),
        index == 2 ? (
            (Platform.isAndroid || Platform.isIOS) &&
                AdHelpeR.isBannerAdLoaded[5] == true ?
            Container(
              width: 0,
              height: 0,
              alignment: Alignment.center,
              margin: EdgeInsets.fromLTRB(0, 0, 0, 0),
              child: AdHelpeR.getBannerAdWidget(5),
            ) : SizedBox.shrink()
        ) : SizedBox.shrink(),
        index == 3 ? (
            (Platform.isAndroid || Platform.isIOS) &&
                AdHelpeR.isBannerAdLoaded[2] == true ?
            Container(
              width: 0,
              height: 0,
              alignment: Alignment.center,
              margin: EdgeInsets.fromLTRB(0, 0, 0, 0),
              child: AdHelpeR.getBannerAdWidget(2),
            ) : SizedBox.shrink()
        ) : SizedBox.shrink(),
        index == 4 ? (
            (Platform.isAndroid || Platform.isIOS) &&
                AdHelpeR.isBannerAdLoaded[1] == true ?
            Container(
              width: 0,
              height: 0,
              alignment: Alignment.center,
              margin: EdgeInsets.fromLTRB(0, 0, 0, 0),
              child: AdHelpeR.getBannerAdWidget(1),
            ) : SizedBox.shrink()
        ) : SizedBox.shrink(),
        //const SizedBox(),
      ],
    )
        : const SizedBox();
  }

  _onOfferImageClick(BuildContext context, Model offerImageData) async {
    if (offerImageData.type == 'products') {
      Navigator.push(
        context,
        PageRouteBuilder(
            pageBuilder: (_, __, ___) => ProductDetail(
              model: offerImageData.list, secPos: 0,
              index: 0, list: true,
            )),
      );
    } else if (offerImageData.type == 'categories') {
      Product item = offerImageData.list;
      if (item.subList == null || item.subList!.isEmpty) {
        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (context) => ProductList(
              name: item.name,
              id: item.id,
              tag: false,
              fromSeller: false,
            ),
          ),
        );
      } else {
        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (context) => SubCategory(
              title: item.name!,
              subList: item.subList,
            ),
          ),
        );
      }
    } else if (offerImageData.type == 'offer_url') {
      String url = offerImageData.urlLink.toString();
      try {
        if (await canLaunchUrl(Uri.parse(url))) {
          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
        } else {
          throw 'Could not launch $url';
        }
      } catch (e) {
        throw 'Something went wrong';
      }
    }
  }
}


class SingleSectionContainer extends StatefulWidget {
  final int index;
  final List<Product> productList;
  final String sectionStyle;
  final String catId;
  final String systemCurrency;
  final AdHelper AdHelperR;

  const SingleSectionContainer(
      {Key? key,
        required this.index,
        required this.productList,
        required this.sectionStyle,
        required this.catId,
        required this.systemCurrency,
        required this.AdHelperR,
      }) : super(key: key);
  @override
  _SingleSectionContainer createState() => _SingleSectionContainer();
}

class _SingleSectionContainer extends State<SingleSectionContainer> {
  int adjustDeco = 0;

  Widget adjustment(){
    setState(() {
      adjustDeco = adjustDeco + 1;
    });
    return(
        SizedBox()
    );
  }

  @override
  Widget build(BuildContext context) {
    var orient = MediaQuery.of(context).orientation;
    //adjustDeco = 0;
    print("--- 423 , section.dart , ---- cat : ${widget.catId} , ${widget.sectionStyle}, ${widget.productList}");

    return widget.productList.isNotEmpty
        ? widget.sectionStyle == DEFAULT
        ? Padding(
      padding: const EdgeInsets.only(top: 5, right: 10, left: 10),
      child:
      Column(
        children: [
          Row(
            children: [
              SizedBox(width: 5,),
              widget.productList.length < 1
                  ? const SizedBox()
                  : widget.productList[0].categoryId == widget.catId ||
                  widget.productList[0].categoryParentId == widget.catId || widget.catId == "1" ?
                    SizedBox(
                height:
                orient == Orientation.portrait
                    ? deviceHeight! * 0.25
                    : deviceHeight! * 0.6,
                width: deviceWidth! * 0.45,
                child: SingleProductContainer(
                  sectionPosition: widget.index,
                  index: 0,
                  pictureFlex: 8,
                  textFlex: 4,
                  productDetails: widget.productList[0],
                  length: widget.productList.length,
                  showDiscountAtSameLine: true,
                  SysCurrency: widget.systemCurrency,
                  adHelper: widget.AdHelperR,
                )
              ): adjustment(),

              SizedBox(width: adjustDeco == 0 ? 10 : 5,),

              widget.productList.length < 2
                  ? const SizedBox()
                  : widget.productList[1].categoryId == widget.catId ||
                  widget.productList[1].categoryParentId == widget.catId || widget.catId == "1" ?
                    SizedBox(
                height:
                orient == Orientation.portrait
                    ? deviceHeight! * 0.25
                    : deviceHeight! * 0.6,
                width: deviceWidth! * 0.45,
                child: SingleProductContainer(
                  sectionPosition: widget.index,
                  index: 1,
                  pictureFlex: 8,
                  textFlex: 4,
                  productDetails: widget.productList[1],
                  length: widget.productList.length,
                  showDiscountAtSameLine: true,
                  SysCurrency: widget.systemCurrency,
                  adHelper: widget.AdHelperR,
                ),
              ):adjustment(),
              //SizedBox(width: adjustDeco > 0 ? 10 : 0,),

              // adjustDeco >= 1 && (widget.productList[2].categoryId == widget.catId ||
              //     widget.productList[2].categoryParentId == widget.catId || widget.catId == "1" )?
              //   SizedBox(
              //   height:
              //   orient == Orientation.portrait
              //   ? deviceHeight! * 0.25
              //       : deviceHeight! * 0.6,
              //   width: deviceWidth! * 0.45,
              //   child: SingleProductContainer(
              //   sectionPosition: widget.index,
              //   index: 2,
              //   pictureFlex: 8,
              //   textFlex: 4,
              //   productDetails: widget.productList[2],
              //   length: widget.productList.length,
              //   showDiscountAtSameLine: true,
              //   SysCurrency: widget.systemCurrency,
              //   adHelper: widget.AdHelperR,
              //   ),
              //   ):adjustment(),
              //
              // adjustDeco >= 2 && (widget.productList[3].categoryId == widget.catId ||
              //     widget.productList[3].categoryParentId == widget.catId || widget.catId == "1" )?
              // SizedBox(
              //   height:
              //   orient == Orientation.portrait
              //       ? deviceHeight! * 0.25
              //       : deviceHeight! * 0.6,
              //   width: deviceWidth! * 0.45,
              //   child: SingleProductContainer(
              //     sectionPosition: widget.index,
              //     index: 3,
              //     pictureFlex: 8,
              //     textFlex: 4,
              //     productDetails: widget.productList[3],
              //     length: widget.productList.length,
              //     showDiscountAtSameLine: true,
              //     SysCurrency: widget.systemCurrency,
              //     adHelper: widget.AdHelperR,
              //   ),
              // ):adjustment(),

            ],
          ),

          SizedBox(height: adjustDeco < 2 ? 10 : 0,),
          adjustDeco == 0 ?
          Row(
            children: [
              widget.productList.length < 3
                  ? const SizedBox()
                  : SizedBox(
                height:
                orient == Orientation.portrait
                    ? deviceHeight! * 0.25
                    : deviceHeight! * 0.6,
                width: deviceWidth! * 0.45,
                child: widget.productList[2].categoryId == widget.catId ||
                    widget.productList[2].categoryParentId == widget.catId || widget.catId == "1" ?
                SingleProductContainer(
                  sectionPosition: widget.index,
                  index: 2,
                  pictureFlex: 8,
                  textFlex: 4,
                  productDetails: widget.productList[2],
                  length: widget.productList.length,
                  showDiscountAtSameLine: true,
                  SysCurrency: widget.systemCurrency,
                  adHelper: widget.AdHelperR,
                ):SizedBox(),
              ),
              SizedBox(width: 10,),
              widget.productList.length < 4
                  ? const SizedBox()
                  : SizedBox(
                height:
                orient == Orientation.portrait
                    ? deviceHeight! * 0.25
                    : deviceHeight! * 0.6,
                width: deviceWidth! * 0.45,
                child: widget.productList[3].categoryId == widget.catId ||
                    widget.productList[3].categoryParentId == widget.catId || widget.catId == "1" ?
                SingleProductContainer(
                  sectionPosition: widget.index,
                  index: 3,
                  pictureFlex: 8,
                  textFlex: 4,
                  productDetails: widget.productList[3],
                  length: widget.productList.length,
                  showDiscountAtSameLine: true,
                  SysCurrency: widget.systemCurrency,
                  adHelper: widget.AdHelperR,
                ):SizedBox(),
              ),
            ],
          ) : SizedBox(),
        ],
      )
      // GridView.count(
      //   padding: const EdgeInsetsDirectional.only(top: 5),
      //   crossAxisCount: 2,
      //   shrinkWrap: true,
      //   childAspectRatio: 0.810,
      //   mainAxisSpacing: 8,
      //   crossAxisSpacing: 8,
      //   physics: const NeverScrollableScrollPhysics(),
      //   children: List.generate(
      //     productList.length < 4 ? productList.length : 4,
      //         (productIndex) {
      //           print("--- 440 , section.dart , ----${productIndex} -> Parent : ${productList[productIndex].categoryParentId}");
      //           print("--- 441 , section.dart , ---- cat id : ${productList[productIndex].categoryId}");
      //       return productList[productIndex].categoryId == catId ||
      //           productList[productIndex].categoryParentId == catId || catId == "1" ?
      //       SingleProductContainer(
      //         sectionPosition: index,
      //         index: productIndex,
      //         pictureFlex: 19,
      //         textFlex: 8,
      //         productDetails: productList[productIndex],
      //         length: productList.length,
      //         showDiscountAtSameLine: true,
      //         SysCurrency: systemCurrency,
      //         adHelper: AdHelperR,
      //       ):
      //       SizedBox();
      //     },
      //   ),
      // ),
    )
        : widget.sectionStyle == STYLE1
        ? Padding(
      padding: const EdgeInsets.only(top: 8, right: 10, left: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            flex: 4,
            fit: FlexFit.loose,
            child: SizedBox(
              height: orient == Orientation.portrait
                  ? deviceHeight! * 0.51
                  : deviceHeight!,
              child: widget.productList[0].categoryId == widget.catId ||
                  widget.productList[0].categoryParentId == widget.catId || widget.catId == "1" ?
              SingleProductContainer(
                sectionPosition: widget.index,
                index: 0,
                pictureFlex: 10,
                textFlex: 2,
                productDetails: widget.productList[0],
                length: widget.productList.length,
                showDiscountAtSameLine: true,
                SysCurrency: widget.systemCurrency,
                adHelper: widget.AdHelperR,
              ): SizedBox(),
            ),
          ),
          Flexible(
            flex: 3,
            fit: FlexFit.loose,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  widget.productList.length < 2
                      ? const SizedBox()
                      : SizedBox(
                    height: orient == Orientation.portrait
                        ? deviceHeight! * 0.25
                        : deviceHeight! * 0.6,
                    child: widget.productList[1].categoryId == widget.catId ||
                        widget.productList[1].categoryParentId == widget.catId || widget.catId == "1" ?
                    SingleProductContainer(
                      sectionPosition: widget.index,
                      index: 1,
                      pictureFlex: 8,
                      textFlex: 4,
                      productDetails: widget.productList[1],
                      length: widget.productList.length,
                      showDiscountAtSameLine: true,
                      SysCurrency: widget.systemCurrency,
                      adHelper: widget.AdHelperR,
                    ):SizedBox(),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: widget.productList.length < 3
                        ? const SizedBox()
                        : SizedBox(
                      height: orient == Orientation.portrait
                          ? deviceHeight! * 0.25
                          : deviceHeight! * 0.6,
                      child: widget.productList[2].categoryId == widget.catId ||
                          widget.productList[2].categoryParentId == widget.catId || widget.catId == "1" ?
                      SingleProductContainer(
                        sectionPosition: widget.index,
                        index: 2,
                        pictureFlex: 8,
                        textFlex: 4,
                        productDetails: widget.productList[2],
                        length: widget.productList.length,
                        showDiscountAtSameLine: true,
                        SysCurrency: widget.systemCurrency,
                        adHelper: widget.AdHelperR,
                      ):SizedBox(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    )
        : widget.sectionStyle == STYLE2
        ? Padding(
      padding:
      const EdgeInsets.only(top: 8, right: 10, left: 10),
      child: Row(
        children: [
          Flexible(
            flex: 3,
            fit: FlexFit.loose,
            child: Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: orient == Orientation.portrait
                        ? deviceHeight! * 0.25
                        : deviceHeight! * 0.6,
                    child: widget.productList[0].categoryId == widget.catId ||
                        widget.productList[0].categoryParentId == widget.catId || widget.catId == "1" ?
                    SingleProductContainer(
                      sectionPosition: widget.index,
                      index: 0,
                      pictureFlex: 8,
                      textFlex: 4,
                      productDetails: widget.productList[0],
                      length: widget.productList.length,
                      showDiscountAtSameLine: true,
                      SysCurrency: widget.systemCurrency,
                      adHelper: widget.AdHelperR,
                    ):SizedBox(),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: widget.productList.length < 2
                        ? const SizedBox()
                        : SizedBox(
                      height:
                      orient == Orientation.portrait
                          ? deviceHeight! * 0.25
                          : deviceHeight! * 0.6,
                      child: widget.productList[1].categoryId == widget.catId ||
                          widget.productList[1].categoryParentId == widget.catId || widget.catId == "1" ?
                      SingleProductContainer(
                        sectionPosition: widget.index,
                        index: 1,
                        pictureFlex: 8,
                        textFlex: 4,
                        productDetails: widget.productList[1],
                        length: widget.productList.length,
                        showDiscountAtSameLine: true,
                        SysCurrency: widget.systemCurrency,
                        adHelper: widget.AdHelperR,
                      ):SizedBox(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Flexible(
            flex: 4,
            fit: FlexFit.loose,
            child: widget.productList.length < 3
                ? const SizedBox()
                : SizedBox(
              height: orient == Orientation.portrait
                  ? deviceHeight! * 0.51
                  : deviceHeight!,
              child: widget.productList[2].categoryId == widget.catId ||
                  widget.productList[2].categoryParentId == widget.catId || widget.catId == "1" ?
              SingleProductContainer(
                sectionPosition: widget.index,
                index: 2,
                pictureFlex: 10,
                textFlex: 2,
                productDetails: widget.productList[2],
                length: widget.productList.length,
                showDiscountAtSameLine: true,
                SysCurrency: widget.systemCurrency,
                adHelper: widget.AdHelperR,
              ):SizedBox(),
            ),
          ),
        ],
      ),
    )
        : widget.sectionStyle == STYLE3
        ? Padding(
      padding: const EdgeInsets.only(
        top: 8,
        right: 10,
        left: 10,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            flex: 1,
            fit: FlexFit.loose,
            child: SizedBox(
              height: orient == Orientation.portrait
                  ? deviceHeight! * 0.35
                  : deviceHeight! * 0.6,
              child: widget.productList[0].categoryId == widget.catId ||
                  widget.productList[0].categoryParentId == widget.catId || widget.catId == "1" ?
              SingleProductContainer(
                sectionPosition: widget.index,
                index: 0,
                pictureFlex: 7,
                textFlex: 2,
                productDetails: widget.productList[0],
                length: widget.productList.length,
                showDiscountAtSameLine: true,
                SysCurrency: widget.systemCurrency,
                adHelper: widget.AdHelperR,
              ):SizedBox(),
            ),
          ),
          SizedBox(
            height: orient == Orientation.portrait
                ? deviceHeight! * 0.35
                : deviceHeight! * 0.6,
            child: Row(
              children: [
                Flexible(
                  flex: 1,
                  fit: FlexFit.loose,
                  child: widget.productList.length < 2
                      ? const SizedBox()
                      : Padding(
                    padding: const EdgeInsets.only(
                        right: 8, top: 5),
                    child: widget.productList[1].categoryId == widget.catId ||
                        widget.productList[1].categoryParentId == widget.catId || widget.catId == "1" ?
                    SingleProductContainer(
                      sectionPosition: widget.index,
                      index: 1,
                      pictureFlex: 7,
                      textFlex: 3,
                      productDetails: widget.productList[1],
                      length: widget.productList.length,
                      showDiscountAtSameLine: true,
                      SysCurrency: widget.systemCurrency,
                      adHelper: widget.AdHelperR,
                    ):SizedBox(),
                  ),
                ),
                Flexible(
                  flex: 1,
                  fit: FlexFit.loose,
                  child: widget.productList.length < 3
                      ? const SizedBox()
                      : Padding(
                    padding: const EdgeInsets.only(
                        right: 8, top: 8),
                    child: widget.productList[2].categoryId == widget.catId ||
                        widget.productList[2].categoryParentId == widget.catId || widget.catId == "1" ?
                    SingleProductContainer(
                      sectionPosition: widget.index,
                      index: 2,
                      pictureFlex: 7,
                      textFlex: 3,
                      productDetails: widget.productList[2],
                      length: widget.productList.length,
                      showDiscountAtSameLine: true,
                      SysCurrency: widget.systemCurrency,
                      adHelper: widget.AdHelperR,
                    ):SizedBox(),
                  ),
                ),
                Flexible(
                  flex: 1,
                  fit: FlexFit.loose,
                  child: widget.productList.length < 4
                      ? const SizedBox()
                      : Padding(
                    padding: const EdgeInsets.only(
                        top: 8),
                    child: widget.productList[3].categoryId == widget.catId ||
                        widget.productList[3].categoryParentId == widget.catId || widget.catId == "1" ?
                    SingleProductContainer(
                      sectionPosition: widget.index,
                      index: 3,
                      pictureFlex: 7,
                      textFlex: 3,
                      productDetails: widget.productList[3],
                      length: widget.productList.length,
                      showDiscountAtSameLine: true,
                      SysCurrency: widget.systemCurrency,
                      adHelper: widget.AdHelperR,
                    ):SizedBox(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    )
        : widget.sectionStyle == STYLE4
        ? Padding(
      padding: const EdgeInsets.only(
          top: 8, right: 10, left: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            flex: 1,
            fit: FlexFit.loose,
            child: SizedBox(
              height: orient == Orientation.portrait
                  ? deviceHeight! * 0.25
                  : deviceHeight! * 0.6,
              child: widget.productList[0].categoryId == widget.catId ||
                  widget.productList[0].categoryParentId == widget.catId || widget.catId == "1" ?
              SingleProductContainer(
                sectionPosition: widget.index,
                index: 0,
                pictureFlex: 10,
                textFlex: 4,
                productDetails: widget.productList[0],
                length: widget.productList.length,
                showDiscountAtSameLine: true,
                SysCurrency: widget.systemCurrency,
                adHelper: widget.AdHelperR,
              ):SizedBox(),
            ),
          ),
          SizedBox(
            height: orient == Orientation.portrait
                ? deviceHeight! * 0.25
                : deviceHeight! * 0.6,
            child: Row(
              children: [
                Flexible(
                  flex: 1,
                  fit: FlexFit.loose,
                  child: widget.productList.length < 2
                      ? const SizedBox()
                      : Padding(
                    padding:
                    const EdgeInsets.only(
                      right: 8,
                      top: 8,
                    ),
                    child: widget.productList[1].categoryId == widget.catId ||
                        widget.productList[1].categoryParentId == widget.catId || widget.catId == "1" ?
                    SingleProductContainer(
                      sectionPosition: widget.index,
                      index: 1,
                      pictureFlex: 8,
                      textFlex: 4,
                      productDetails: widget.productList[1],
                      length: widget.productList.length,
                      showDiscountAtSameLine: true,
                      SysCurrency: widget.systemCurrency,
                      adHelper: widget.AdHelperR,
                    ):SizedBox(),
                  ),
                ),
                Flexible(
                  flex: 1,
                  fit: FlexFit.loose,
                  child: widget.productList.length < 3
                      ? const SizedBox()
                      : Padding(
                    padding:
                    const EdgeInsets.only(
                      top: 8,
                    ),
                    child: widget.productList[2].categoryId == widget.catId ||
                        widget.productList[2].categoryParentId == widget.catId || widget.catId == "1" ?
                    SingleProductContainer(
                      sectionPosition: widget.index,
                      index: 2,
                      pictureFlex: 8,
                      textFlex: 4,
                      productDetails: widget.productList[2],
                      length: widget.productList.length,
                      showDiscountAtSameLine: true,
                      SysCurrency: widget.systemCurrency,
                      adHelper: widget.AdHelperR,
                    ):SizedBox(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ) : widget.sectionStyle == STYLE5
        ? Padding(
      padding: const EdgeInsets.only(
          top: 8, right: 10, left: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            flex: 1,
            fit: FlexFit.loose,
            child: SizedBox(
              height: orient == Orientation.portrait
                  ? deviceHeight! * 0.25
                  : deviceHeight! * 0.6,
              child: widget.productList[0].categoryId == widget.catId ||
                  widget.productList[0].categoryParentId == widget.catId || widget.catId == "1" ?
              SingleProductContainer(
                sectionPosition: widget.index,
                index: 0,
                pictureFlex: 10,
                textFlex: 4,
                productDetails: widget.productList[0],
                length: widget.productList.length,
                showDiscountAtSameLine: true,
                SysCurrency: widget.systemCurrency,
                adHelper: widget.AdHelperR,
              ):SizedBox(),
            ),
          ),
          widget.productList.length < 2
              ? const SizedBox() :
          Flexible(
            flex: 1,
            fit: FlexFit.loose,
            child: SizedBox(
              height: orient == Orientation.portrait
                  ? deviceHeight! * 0.25
                  : deviceHeight! * 0.6,
              child: widget.productList[1].categoryId == widget.catId ||
                  widget.productList[1].categoryParentId == widget.catId || widget.catId == "1" ?
              SingleProductContainer(
                sectionPosition: widget.index,
                index: 1,
                pictureFlex: 10,
                textFlex: 4,
                productDetails: widget.productList[1],
                length: widget.productList.length,
                showDiscountAtSameLine: true,
                SysCurrency: widget.systemCurrency,
                adHelper: widget.AdHelperR,
              ):SizedBox(),
            ),
          ),
          widget.productList.length < 3
              ? const SizedBox() :
          Flexible(
            flex: 1,
            fit: FlexFit.loose,
            child: SizedBox(
              height: orient == Orientation.portrait
                  ? deviceHeight! * 0.25
                  : deviceHeight! * 0.6,
              child: widget.productList[2].categoryId == widget.catId ||
                  widget.productList[2].categoryParentId == widget.catId || widget.catId == "1" ?
              SingleProductContainer(
                sectionPosition: widget.index,
                index: 2,
                pictureFlex: 10,
                textFlex: 4,
                productDetails: widget.productList[2],
                length: widget.productList.length,
                showDiscountAtSameLine: true,
                SysCurrency: widget.systemCurrency,
                adHelper: widget.AdHelperR,
              ):SizedBox(),
            ),
          ),
          widget.productList.length < 4
              ? const SizedBox() :
          Flexible(
            flex: 1,
            fit: FlexFit.loose,
            child: SizedBox(
              height: orient == Orientation.portrait
                  ? deviceHeight! * 0.25
                  : deviceHeight! * 0.6,
              child: widget.productList[3].categoryId == widget.catId ||
                  widget.productList[3].categoryParentId == widget.catId || widget.catId == "1" ?
              SingleProductContainer(
                sectionPosition: widget.index,
                index: 3,
                pictureFlex: 10,
                textFlex: 4,
                productDetails: widget.productList[3],
                length: widget.productList.length,
                showDiscountAtSameLine: true,
                SysCurrency: widget.systemCurrency,
                adHelper: widget.AdHelperR,
              ):SizedBox(),
            ),
          ),
          widget.productList.length < 5
              ? const SizedBox() :
          Flexible(
            flex: 1,
            fit: FlexFit.loose,
            child: SizedBox(
              height: orient == Orientation.portrait
                  ? deviceHeight! * 0.25
                  : deviceHeight! * 0.6,
              child: widget.productList[4].categoryId == widget.catId ||
                  widget.productList[4].categoryParentId == widget.catId || widget.catId == "1" ?
              SingleProductContainer(
                sectionPosition: widget.index,
                index: 4,
                pictureFlex: 10,
                textFlex: 4,
                productDetails: widget.productList[4],
                length: widget.productList.length,
                showDiscountAtSameLine: true,
                SysCurrency: widget.systemCurrency,
                adHelper: widget.AdHelperR,
              ):SizedBox(),
            ),
          ),
          widget.productList.length < 6
              ? const SizedBox() :
          Flexible(
            flex: 1,
            fit: FlexFit.loose,
            child: SizedBox(
              height: orient == Orientation.portrait
                  ? deviceHeight! * 0.25
                  : deviceHeight! * 0.6,
              child: widget.productList[5].categoryId == widget.catId ||
                  widget.productList[5].categoryParentId == widget.catId || widget.catId == "1" ?
              SingleProductContainer(
                sectionPosition: widget.index,
                index: 5,
                pictureFlex: 10,
                textFlex: 4,
                productDetails: widget.productList[5],
                length: widget.productList.length,
                showDiscountAtSameLine: true,
                SysCurrency: widget.systemCurrency,
                adHelper: widget.AdHelperR,
              ):SizedBox(),
            ),
          ),
          widget.productList.length < 7
              ? const SizedBox() :
          Flexible(
            flex: 1,
            fit: FlexFit.loose,
            child: SizedBox(
              height: orient == Orientation.portrait
                  ? deviceHeight! * 0.25
                  : deviceHeight! * 0.6,
              child: widget.productList[6].categoryId == widget.catId ||
                  widget.productList[6].categoryParentId == widget.catId || widget.catId == "1" ?
              SingleProductContainer(
                sectionPosition: widget.index,
                index: 6,
                pictureFlex: 10,
                textFlex: 4,
                productDetails: widget.productList[6],
                length: widget.productList.length,
                showDiscountAtSameLine: true,
                SysCurrency: widget.systemCurrency,
                adHelper: widget.AdHelperR,
              ):SizedBox(),
            ),
          ),

        ],
      ),
    ) : widget.sectionStyle == STYLE6
        ? Padding(
      padding: const EdgeInsets.only(
          top: 8, right: 10, left: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            flex: 1,
            fit: FlexFit.loose,
            child: SizedBox(
              height: orient == Orientation.portrait
                  ? deviceHeight! * 0.25
                  : deviceHeight! * 0.6,
              child: widget.productList[0].categoryId == widget.catId ||
                  widget.productList[0].categoryParentId == widget.catId || widget.catId == "1" ?
              SingleProductContainer(
                sectionPosition: widget.index,
                index: 0,
                pictureFlex: 10,
                textFlex: 4,
                productDetails: widget.productList[0],
                length: widget.productList.length,
                showDiscountAtSameLine: true,
                SysCurrency: widget.systemCurrency,
                adHelper: widget.AdHelperR,
              ):SizedBox(),
            ),
          ),
          SizedBox(
            height: orient == Orientation.portrait
                ? deviceHeight! * 0.25
                : deviceHeight! * 0.6,
            child: Row(
              children: [
                Flexible(
                  flex: 1,
                  fit: FlexFit.loose,
                  child: widget.productList.length < 2
                      ? const SizedBox()
                      : Padding(
                    padding:
                    const EdgeInsets.only(
                      right: 8,
                      top: 8,
                    ),
                    child: widget.productList[1].categoryId == widget.catId ||
                        widget.productList[1].categoryParentId == widget.catId || widget.catId == "1" ?
                    SingleProductContainer(
                      sectionPosition: widget.index,
                      index: 1,
                      pictureFlex: 8,
                      textFlex: 4,
                      productDetails: widget.productList[1],
                      length: widget.productList.length,
                      showDiscountAtSameLine: true,
                      SysCurrency: widget.systemCurrency,
                      adHelper: widget.AdHelperR,
                    ):SizedBox(),
                  ),
                ),
                Flexible(
                  flex: 1,
                  fit: FlexFit.loose,
                  child: widget.productList.length < 3
                      ? const SizedBox()
                      : Padding(
                    padding:
                    const EdgeInsets.only(
                      top: 8,
                    ),
                    child: widget.productList[2].categoryId == widget.catId ||
                        widget.productList[2].categoryParentId == widget.catId || widget.catId == "1" ?
                    SingleProductContainer(
                      sectionPosition: widget.index,
                      index: 2,
                      pictureFlex: 8,
                      textFlex: 4,
                      productDetails: widget.productList[2],
                      length: widget.productList.length,
                      showDiscountAtSameLine: true,
                      SysCurrency: widget.systemCurrency,
                      adHelper: widget.AdHelperR,
                    ):SizedBox(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    )  : widget.sectionStyle == STYLE7
        ? Container(
      padding: const EdgeInsets.only(
          top: 8, right: 10, left: 10),
      height: 200,
      child: ListView.builder(
          itemCount: widget.productList.length < 4 ? widget.productList.length : 4,
          scrollDirection: Axis.horizontal,
          shrinkWrap: true,
          physics: const AlwaysScrollableScrollPhysics(),
          itemBuilder: (context, productIndex7) {
            print("1099 , section.dart , catId : ${widget.catId}");
            return widget.productList[productIndex7].categoryId == widget.catId || widget.catId == "1" ||
                int.tryParse(widget.catId.toString()) == 1 ?
            //Text("==>${productList[productIndex7].image}")
            Container(
                height: 200,
                width: 200,
                padding: const EdgeInsets.only(top: 0, right: 10, left: 0),

                child: SingleProductContainer(
                  sectionPosition: widget.index,
                  index: productIndex7,
                  pictureFlex: 19,
                  textFlex: 8,
                  productDetails: widget.productList[productIndex7],
                  length: widget.productList.length < 4 ? widget.productList.length : 4,
                  showDiscountAtSameLine: true,
                  SysCurrency: widget.systemCurrency,
                  adHelper: widget.AdHelperR,
                )

            )
                : SizedBox();
          }
      ),
    ) : Padding(
      padding: const EdgeInsets.all(15.0),
      child: GridView.count(
        padding:
        const EdgeInsetsDirectional.only(top: 5),
        crossAxisCount: 2,
        shrinkWrap: true,
        childAspectRatio: 1.2,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        children: List.generate(
          widget.productList.length < 6
              ? widget.productList.length
              : 6,
              (index) {
            return widget.productList[index].categoryId == widget.catId ||
                widget.productList[index].categoryParentId == widget.catId || widget.catId == "1" ?
            SingleProductContainer(
              sectionPosition: index,
              index: index,
              pictureFlex: 1,
              textFlex: 1,
              productDetails: widget.productList[index],
              length: widget.productList.length,
              showDiscountAtSameLine: true,
              SysCurrency: widget.systemCurrency,
              adHelper: widget.AdHelperR,
            ):SizedBox();
          },
        ),
      ),
    )
        : const SizedBox();
  }
}
