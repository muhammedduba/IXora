import 'dart:async';

import 'package:flutter/material.dart';

import '../../features/lemnas/models/lemna_model.dart';
import '../../features/lemnas/viewmodel/lemna_viewmodel.dart';
import '../di/di.dart';
import '../theme/app_colors.dart';

class SimpleDropDown extends StatefulWidget {
  //final bool enable;
 // final List<String> items;
  final String? selectedItem;
  final Function(String)? onSelected;
  final String defaultText;
  final bool isVertical;
  final String? label;
  final StreamController<int>? stream;
  final TextEditingController? textEditingController;
  const SimpleDropDown(
      {Key? key,
     // required this.items,
       this.onSelected,
      this.selectedItem,
      this.defaultText = '',
      this.isVertical = true,
      this.label,
     // this.enable = true,
      this.textEditingController,
      this.stream})
      : super(key: key);

  @override
  State<SimpleDropDown> createState() => _SimpleDropDownState();
}

class _SimpleDropDownState extends State<SimpleDropDown> {
  late List<DropdownMenuItem<String>> _dropDownMenuItems;
  late String? _currentGroup;
  final  LemnaViewModelTem _viewModelTem = instance<LemnaViewModelTem>();
  Map<String, int> lemnaIds = <String, int>{};
  List<String> items=[];
  bool enable=false;

/*  @override
  void didUpdateWidget(covariant oldWidget) {
    if (widget.reset!) {
      _currentGroup = null;
      widget.reset != false;
      setState(() {});
    }
    super.didUpdateWidget(oldWidget);
  }*/

  @override
  void initState() {
    super.initState();
    _dropDownMenuItems = getDropDownMenuItems();
    _currentGroup = widget.selectedItem;



    _viewModelTem.outData.listen((data) {
      lemnaIds.clear();
      for ( LemnaModel lemna in (data.lemnas?? [])) {
        //lemnaIds.addAll({"lemna ${(data.lemnas?? []).indexOf(lemna)+1}":lemna.lemnaId ?? 0});
        lemnaIds.addAll({"lemna ${lemna.lemnaId}":lemna.lemnaId ?? 0});
      }
      List<String> temItems=lemnaIds.keys.toList();
      if(temItems.length!=items.length){
        items=lemnaIds.keys.toList();
        _dropDownMenuItems = getDropDownMenuItems();
/*        if (!items.contains(_currentGroup) &&
            _currentGroup != null &&
            items.isNotEmpty) {
          _currentGroup = items.first;
          enable=true;
        }*/
        if(items.isNotEmpty) {
          if (_currentGroup == null || !items.contains(_currentGroup)) {
            enable = true;
            _currentGroup = items.first;
            _viewModelTem.setLemna(lemnaIds[_currentGroup] ?? 0);
          }
        }
       else
          {
            enable=false;
            _currentGroup =null;
          }
        setState(() {});
      }



    });

  }

  List<DropdownMenuItem<String>> getDropDownMenuItems() {
    List<DropdownMenuItem<String>> dropDownItems = [];
    for (String group in items) {
      dropDownItems.add(DropdownMenuItem(
          value: group,
          child: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              group,
            ),
          )));
    }
    return dropDownItems;
  }

  void changedDropDownItem(String selectedGroup) {
    setState(() {
      //int newIndex = _groups.indexOf(selectedGroup);
      _currentGroup = selectedGroup;
      //setRegion(newIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 0.0, horizontal: 8.0),
      child: Flex(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        direction: widget.isVertical ? Axis.vertical : Axis.horizontal,
        children: [
          (widget.label?.isNotEmpty ?? false)
              ? Flexible(
                  flex: 1,
                  fit: FlexFit.loose,
                  child: Text(
                    widget.label!,
                    style: Theme.of(context)
                        .textTheme
                        .bodyText1!
                        .copyWith(fontWeight: FontWeight.bold, fontSize: 16),
                    textAlign: TextAlign.left,
                  ),
                )
              : const SizedBox(),
          (widget.label?.isNotEmpty ?? false)
              ? const SizedBox(
                  width: 5,
                )
              : const SizedBox(),
          Flexible(
            flex: 1,
            fit: FlexFit.loose,
            child: SizedBox(
              height: 30,

              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: enable ? AppColors.blackRalColor : const Color(
                      0xff1f1b1b),
                  border: Border.all(
                      color: enable ? AppColors.accentColor : Colors.grey),
                ),
                child: DropdownButton(
                  iconEnabledColor: AppColors.accentColor,
                    elevation: 5,
                    alignment: AlignmentDirectional.center,
                    hint: (widget.selectedItem?.isNotEmpty ?? false)
                        ? null
                        : Padding(
                            padding: const EdgeInsets.only(right: 50, left: 8),
                            child: Text(widget.defaultText,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyText1!
                                    .apply(color: AppColors.greyBlueBackground)
                                    .copyWith(fontSize: 16)),
                          ),
                    underline: const SizedBox(),
                    value: _currentGroup,
                    items: _dropDownMenuItems,
                    isExpanded: true,
                    dropdownColor: AppColors.blackRalColor,
                    style: TextStyle(color: AppColors.whiteRalColor),
                    onChanged: enable
                        ? (selectedValue) {
                            String val = selectedValue.toString();
                            //widget.onSelected(val);
                            _viewModelTem.setLemna(lemnaIds[selectedValue]??0);
                            changedDropDownItem(val);

                          }
                        : null),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
/*                    dialogBox: false,
                    menuConstraints:
                        const BoxConstraints(maxHeight: 500, minHeight: 10),
                    padding: 0,
                    iconSize: 15,
                    style: Theme.of(context)
                        .textTheme
                        .bodyText1!
                        .apply(color: AppColors.greyBlueBackground)
                        .copyWith(fontSize: 16),*/
