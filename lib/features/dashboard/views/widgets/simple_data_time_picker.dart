
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';

import '../../../../core/shared_widget/datetime_picker_formfield.dart';
import '../../../../core/theme/app_colors.dart';

class SimpleDataTimePicker extends StatefulWidget {
  final bool enable;
  final Function(DateTime?) onSelected;
  final String defaultText;
  final bool isVertical;
  final String? label;
  final DateTime? startDatetime;
  final DateTime? endDatetime;
  final DateTime? initialDate;
  final TextEditingController? textEditingController;
  const SimpleDataTimePicker(
      {Key? key,
      required this.onSelected,
      this.defaultText = '',
      this.isVertical = true,
      this.label,
      this.enable = true,
      this.startDatetime,
      this.endDatetime,
      this.initialDate,
      this.textEditingController})
      : super(key: key);

  @override
  State<SimpleDataTimePicker> createState() => _SimpleDataTimePickerState();
}

class _SimpleDataTimePickerState extends State<SimpleDataTimePicker> {
  ColorScheme colorSchemeCalender = ColorScheme(
      background: AppColors.blackRalColor,
      primary: AppColors.appBarColor,
      secondary: const Color.fromRGBO(44, 84, 162, 1),
      primaryContainer: AppColors.primaryColor,
      onBackground: AppColors.whiteRalColor,
      onPrimary: AppColors.whiteRalColor,
      onSurface: AppColors.whiteRalColor,
      onSecondary: AppColors.whiteRalColor,
      onError: Colors.red,
      secondaryContainer: AppColors.warningDark,
      surface: AppColors.appBarColor,
      error: Colors.red,
      brightness: Brightness.dark);
  ColorScheme colorSchemeTimePicker = ColorScheme(
      background: AppColors.blackRalColor,
      primary: AppColors.appBarColor,
      secondary: const Color.fromRGBO(44, 84, 162, 1),
      primaryContainer: AppColors.primaryColor,
      onBackground: AppColors.whiteRalColor,
      onPrimary: AppColors.whiteRalColor,
      onSurface: AppColors.whiteRalColor,
      onSecondary: AppColors.whiteRalColor,
      onError: Colors.red,
      secondaryContainer: AppColors.warningDark,
      surface: AppColors.blackRalColor,
      error: Colors.red,
      brightness: Brightness.dark);
  TextTheme textTheme = TextTheme(
      displayLarge: TextStyle(
          fontSize: 28.0, fontWeight: FontWeight.w700, color: AppColors.blackRalColor),
      displayMedium: TextStyle(
          fontSize: 24.0, fontWeight: FontWeight.bold, color: AppColors.blackRalColor),
      displaySmall: TextStyle(
          fontSize: 21.0, fontWeight: FontWeight.bold, color: AppColors.blackRalColor),
      headlineMedium: TextStyle(
          fontSize: 28.0, fontWeight: FontWeight.bold, color: AppColors.blackRalColor),
      headlineSmall: TextStyle(
          fontSize: 14.0, fontWeight: FontWeight.bold, color: AppColors.blackRalColor),
      titleLarge: TextStyle(
          fontSize: 14.0,
          fontWeight: FontWeight.normal,
          color: AppColors.whiteRalColor),
      bodySmall: TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.normal,
          color: AppColors.whiteRalColor),
      labelSmall: TextStyle(
          fontSize: 14.0,
          fontWeight: FontWeight.normal,
          color: AppColors.whiteRalColor),
      bodyLarge: TextStyle(
          fontSize: 19.0,
          fontWeight: FontWeight.normal,
          color: AppColors.whiteRalColor),
      bodyMedium: TextStyle(
          fontSize: 14.0, fontWeight: FontWeight.w300, color: AppColors.black),
      labelLarge: TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.w600,
          color: AppColors.buttonTextColor));

  @override
  void initState() {
    super.initState();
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
                        .copyWith(fontSize: 16,color: AppColors.whiteRalColor),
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
                  color: widget.enable ? AppColors.whiteRalColor :  const Color(
                      0xff1f1b1b),
                  //  border: Border.all(color: Colors.black26),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 0, bottom: 0),
                  child: DateTimeField(
                    enabled: widget.enable,
                    style: const TextStyle(height: 1),
                    controller: widget.textEditingController,
                    decoration: InputDecoration(
                      prefixIcon:  Icon(Icons.calendar_month,color: widget.enable ? null:AppColors.greyBlueBackground,),
                      isDense: true,
                      enabled: widget.enable,
                      enabledBorder: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.zero),
                        borderSide: BorderSide(
                          color: Colors.black45,
                          width: 1.0,
                        ),
                      ),
                      disabledBorder: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.zero),
                        borderSide: BorderSide(
                          color: Colors.grey,
                          width: 1.0,
                        ),
                      ),
                    ),
                    format: DateFormat("yyyy-MM-dd HH:mm"),
                    onChanged: widget.onSelected,
                    onShowPicker: (context, currentValue) async {
                      final date = await showDatePicker(
                          context: context,
                          builder: (context, child) {
                            return Theme(
                              data: ThemeData.from(
                                  colorScheme: colorSchemeCalender,
                                  useMaterial3: true,
                                  textTheme:
                                      textTheme), // This will change to light theme.
                              child: child!,
                            );
                          },
                          firstDate: widget.startDatetime!,
                          initialDate: widget.initialDate ?? DateTime.now(),
                          lastDate: widget.endDatetime!);
                      if (date != null) {
                        if(context.mounted) {
                          final time = await showTimePicker(
                            builder: (context, child) {
                              return Theme(
                                data: ThemeData.from(
                                    colorScheme: colorSchemeTimePicker,
                                    textTheme: textTheme),
                                // This will change to light theme.
                                child: child!,
                              );
                            },
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(
                                currentValue ?? DateTime.now()),
                          );
                          return DateTimeField.combine(date, time);
                        }
                        return DateTimeField.combine(date, const TimeOfDay(hour: 1, minute: 1));
                      } else {
                        return currentValue;
                      }
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
