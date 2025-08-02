import 'package:websutility_unitedac/Model/Section_Model.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:websutility_unitedac/Helper/Color.dart';
import 'package:websutility_unitedac/Helper/Constant.dart';
//import '../../widgets/appBar.dart';
import 'package:websutility_unitedac/widgets/desing.dart';
import 'package:websutility_unitedac/Screen/Language/languageSettings.dart';
import '../../ProductList&SectionView/ProductList.dart';
import 'SubCategory.dart';

class SubCategory2 extends StatelessWidget {
  final List<Product>? subList;
  final String title;
  const SubCategory2({Key? key, this.subList, required this.title})
      : super(key: key);
  setStateNow() {}
  @override
  Widget build(BuildContext context) {
    print("----------- SubCategory2.dart,           20       subList : ${subList}");
    return Padding(
        padding: const EdgeInsets.only(left: 10, right: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              getTranslated(context, 'category'),
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                fontFamily: 'ubuntu',
                color: Theme.of(context).colorScheme.fontColor,
                fontWeight: FontWeight.w600,
                fontSize: textFontSize16,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(
              height: 5,
            ),

            Container(
              width: MediaQuery.of(context).size.width * 0.95,
              height: MediaQuery.of(context).size.height * 0.15,
              child: GridView.count(
                padding: const EdgeInsets.all(0),
                crossAxisCount: subList!.length >20 ? 2 : 1,
                shrinkWrap: true,
                childAspectRatio: 1.5,
                scrollDirection: Axis.horizontal,
                children: List.generate(subList!.length, (index) {
                  return subCatItem(index, context);
                },
                ),

              ),
            )

          ],
        )
    );
  }

  subCatItem(int index, BuildContext context) {
    return GestureDetector(
      child: Container(
        margin: EdgeInsets.fromLTRB(0, 0, 10, 0),
        decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.white,
            borderRadius: BorderRadius.circular(10)
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(2, 0, 2, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(circularBorderRadius10),
                  child: DesignConfiguration.getCatNotworkImage(
                    boxFit: BoxFit.contain,
                    context: context,
                    heightvalue: 50,
                    widthvalue: 50,
                    placeHolderSize: 50,
                    imageurlString: subList![index].image!,
                  ),
                ),
              ),
            ),
            Text(getTranslated(context, 'CurrentLanguage') == 'English' ?
            '${subList![index].name!}\n' : subList![index].motherTongue == null ?
            '${subList![index].name!}\n' :
            '${subList![index].motherTongue!}\n',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: Theme.of(context).colorScheme.fontColor,
                fontFamily: 'ubuntu',
                fontSize: textFontSize14,
              ),
            )
          ],
        ),
      ),
      onTap: () {
        if (subList![index].subList == null ||
            subList![index].subList!.isEmpty) {
          Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (context) => ProductList(
                name: subList![index].name,
                id: subList![index].id,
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
                subList: subList![index].subList,
                title: subList![index].name ?? '',
              ),
            ),
          );
        }
      },
    );
  }
}
