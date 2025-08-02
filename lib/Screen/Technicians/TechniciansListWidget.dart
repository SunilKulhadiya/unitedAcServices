import 'dart:async';
import 'package:websutility_unitedac/Model/Technicial_Model.dart';
import 'package:websutility_unitedac/Screen/ProductList&SectionView/ProductList.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:websutility_unitedac/Screen/Technicians/TechnicianDetail.dart';
import '../../../Helper/Color.dart';
import '../../../Helper/Constant.dart';
import '../../../Helper/String.dart';
import '../../../Model/Section_Model.dart';
import '../../../Provider/CartProvider.dart';
import '../../../Provider/Favourite/FavoriteProvider.dart';
import '../../../Provider/UserProvider.dart';
import '../../../widgets/desing.dart';
import '../Language/languageSettings.dart';

class TechniciansListWidget extends StatefulWidget {
  List<TechnicianModel>? productList;
  final int? index;
  int? length;
  Function setState;
  TechniciansListWidget({
    Key? key,
    this.productList,
    this.index,
    required this.setState,
    this.length,
  }) : super(key: key);

  @override
  State<TechniciansListWidget> createState() => _TechniciansListWidgetState();
}

class _TechniciansListWidgetState extends State<TechniciansListWidget> {

  @override
  Widget build(BuildContext context) {
    print("llllllllllllllllllllllllllllllllllllllllllllllLLLLLLLLLLLLLLLLLLLLLLLLL");
    if (widget.index! < widget.productList!.length) {
      TechnicianModel model = widget.productList![widget.index!];

      return Padding(
          padding: const EdgeInsetsDirectional.only(
              start: 10.0, end: 10.0, top: 5.0),
          child: Consumer<CartProvider>(
              builder: (context, data, _) {

                return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Card(

                        elevation: 0,
                        child: InkWell(
                          borderRadius:
                          BorderRadius.circular(circularBorderRadius10),
                          child: Stack(
                              children: <Widget>[
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Hero(
                                      tag:
                                      '$heroTagUniqueString${widget.index}${model.id}',
                                      child: ClipRRect(
                                        borderRadius: const BorderRadius.only(
                                          topLeft:
                                          Radius.circular(circularBorderRadius4),
                                          bottomLeft:
                                          Radius.circular(circularBorderRadius4),
                                        ),
                                        child: Stack(
                                          children: [
                                            Padding(
                                              padding: EdgeInsets.all(8),
                                              child: DesignConfiguration.getCacheNotworkImage(
                                                boxFit: BoxFit.fitHeight,
                                                context: context,
                                                heightvalue: 125.0,
                                                widthvalue: 110.0,
                                                imageurlString: model.Image!,
                                                placeHolderSize: 125,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding:
                                              const EdgeInsetsDirectional.only(
                                                top: 5.0,
                                                start: 15.0,
                                              ),
                                              child: Text(getTranslated(context, 'CurrentLanguage') == 'English' ?
                                              widget.productList![widget.index!].Name! :
                                              widget.productList![widget.index!].Name_MT!,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleSmall!
                                                    .copyWith(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .fontColor,
                                                    fontWeight: FontWeight.w600,
                                                    fontStyle: FontStyle.normal,
                                                    fontSize: textFontSize20),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                              EdgeInsetsDirectional.only(
                                                top: 3.0,
                                                start: 15,
                                              ),
                                              child: Text("Mob. "+widget.productList![widget.index!].MobileNo!,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleSmall!
                                                    .copyWith(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .fontColor,
                                                    fontWeight: FontWeight.w400,
                                                    fontStyle: FontStyle.normal,
                                                    fontSize: textFontSize14),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                              EdgeInsetsDirectional.only(
                                                top: 3.0,
                                                start: 15,
                                              ),
                                              child: Text(getTranslated(context, 'CurrentLanguage') == 'English' ?
                                              widget.productList![widget.index!].City! :
                                              widget.productList![widget.index!].City_MT!,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleSmall!
                                                    .copyWith(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .fontColor,
                                                    fontWeight: FontWeight.w400,
                                                    fontStyle: FontStyle.normal,
                                                    fontSize: textFontSize14),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                              EdgeInsetsDirectional.only(
                                                top: 3.0,
                                                start: 15,
                                              ),
                                              child: Text(getTranslated(context, 'CurrentLanguage') == 'English' ?
                                              widget.productList![widget.index!].State! :
                                              widget.productList![widget.index!].State_MT!,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleSmall!
                                                    .copyWith(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .fontColor,
                                                    fontWeight: FontWeight.w400,
                                                    fontStyle: FontStyle.normal,
                                                    fontSize: textFontSize14),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                              EdgeInsetsDirectional.only(
                                                top: 3.0,
                                                start: 15,
                                              ),
                                              child: Text(getTranslated(context, 'CurrentLanguage') == 'English' ?
                                              widget.productList![widget.index!].Country! :
                                              widget.productList![widget.index!].Country_MT!,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleSmall!
                                                    .copyWith(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .fontColor,
                                                    fontWeight: FontWeight.w400,
                                                    fontStyle: FontStyle.normal,
                                                    fontSize: textFontSize14),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),

                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ]
                          ),
                          onTap: () {
                            TechnicianModel model = widget.productList![widget.index!];
                            Navigator.push(
                              context,
                              PageRouteBuilder(
                                pageBuilder: (_, __, ___) => TechnicianDetail(
                                  TechDetail: model,
                                  PageTitle: "Technician Detail",
                                  Index: widget.index!,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ]
                );
              }
          )
      );
    } else {
      return const SizedBox();
    }
  }
}
