import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ixora_garphs_hexabitz_mk/features/analysis/models/analysis_model.dart';
import 'package:ixora_garphs_hexabitz_mk/features/analysis/viewmodel/analysis_viewmodel.dart';
import 'package:ixora_garphs_hexabitz_mk/features/readings/viewmodel/readings_viewmodel.dart';

import '../../../../core/di/di.dart';
import '../../../../core/theme/app_colors.dart';

class ReadingsDropDown extends StatefulWidget {
  final bool enable;
  final List<String> items;
  final String? selectedItem;
  final Function(String) onSelected;
  final String defaultText;
  final bool isVertical;
  final String? label;
  final StreamController<int>? stream;
  final TextEditingController? textEditingController;
  final DropDownType dropDownType;
  const ReadingsDropDown(
      {Key? key,
      required this.items,
      required this.onSelected,
      this.selectedItem,
      this.defaultText = '',
      this.isVertical = true,
      this.label,
      this.enable = true,
      this.textEditingController,
      this.stream,
      required this.dropDownType})
      : super(key: key);

  @override
  State<ReadingsDropDown> createState() => _ReadingsDropDownState();
}

class _ReadingsDropDownState extends State<ReadingsDropDown> {
  late List<DropdownMenuItem<String>> _dropDownMenuItems;
  late String? _currentGroup;

  final ReadingsViewModelTem _viewModelTem = instance<ReadingsViewModelTem>();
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
    //_currentGroup =widget.items.isNotEmpty? widget.items.first:null;
    _currentGroup = widget.selectedItem;

    _viewModelTem.outputResetDropdown.listen((isReseted) {
      debugPrint(
          '..............................fire..........................');
      if (isReseted) {
        setState(() {
          _currentGroup = null;
        });
      }
    });
  }

  List<DropdownMenuItem<String>> getDropDownMenuItems() {
    List<DropdownMenuItem<String>> dropDownItems = [];
    for (String group in widget.items) {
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
  void didUpdateWidget(dynamic oldWidget) {
    if (!widget.items.contains(_currentGroup) &&
        _currentGroup != null &&
        widget.items.isNotEmpty) {
      _currentGroup = widget.items.first;
    }
    super.didUpdateWidget(oldWidget);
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
                        .copyWith(fontSize: 16, color: AppColors.whiteRalColor),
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
                  color: widget.enable
                      ? AppColors.whiteRalColor
                      : const Color(0xff1f1b1b),
                  border: Border.all(
                      color:
                          widget.enable ? AppColors.accentColor : Colors.grey),
                ),
                child: DropdownButton(
                    iconEnabledColor: AppColors.blackRalColor,
                    elevation: 5,
                    alignment: AlignmentDirectional.center,
                    hint: (widget.selectedItem?.isNotEmpty ?? false)
                        ? null
                        : Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(right: 50, left: 8),
                              child: Text(widget.defaultText,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyText1!
                                      .apply(
                                        color: AppColors.greyBlueBackground,
                                      )
                                      .copyWith(
                                        fontSize: 16,
                                      )),
                            ),
                          ),
                    underline: const SizedBox(),
                    value: _currentGroup,
                    items: getDropDownMenuItems(),
                    isExpanded: true,
                    dropdownColor: AppColors.whiteRalColor,
                    style: TextStyle(color: AppColors.blackRalColor),
                    onChanged: widget.enable
                        ? (selectedValue) {
                            String val = selectedValue.toString();
                            widget.onSelected(val);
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
