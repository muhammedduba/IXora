
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ixora_garphs_hexabitz_mk/core/di/di.dart';
import 'package:ixora_garphs_hexabitz_mk/core/services/api/api_urls.dart';
import 'package:ixora_garphs_hexabitz_mk/core/services/storage_service.dart';
import 'package:ixora_garphs_hexabitz_mk/core/shared_widget/simple_button.dart';
import 'package:ixora_garphs_hexabitz_mk/core/ui_helpers/redirect_web.dart';
import 'package:ixora_garphs_hexabitz_mk/features/settings/viewmodel/srttings_viewmodel.dart';

import '../../../core/shared_widget/error_widget.dart';
import '../../../core/shared_widget/loading_screen.dart';
import '../../../core/shared_widget/side_menu.dart';
import '../../../core/shared_widget/simple_text_field.dart';
import '../../../core/theme/app_colors.dart';
import '../bloc/settings_bloc/settings_bloc.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SettingsBloc()..add(FetchSettingsData()),
      child: Scaffold(
        //drawer: const SideMenu(),
        appBar: AppBar(
          backgroundColor: AppColors.appBarColor,
          title: Text(
            'Settings',
            style: Theme.of(context)
                .textTheme
                .headline1!
                .apply(color: AppColors.white),
          ),
          centerTitle: true,
        ),
        drawer: const SideMenu(),
        body: Builder(
          builder: (context) => BlocBuilder(
            buildWhen: (_, current) => (current as SettingsState).rebuild,
            bloc: BlocProvider.of<SettingsBloc>(context),
            builder: (context, state) {
              if (state is SettingsLoading) {
                return const LoadingScreen();
              } else if (state is SettingsLoaded) {
                return SettingsView(
                  ip:state.ip ??
                     '0.0.0.0',
                );
              } else if (state is SettingsLoadError) {
                return SimpleErrorWidget(
                  type: state.error.errorType,
                  body: state.error.msg,
                  canClose: false,
                  tryAgainFunction: () {
                    BlocProvider.of<SettingsBloc>(context)
                        .add(FetchSettingsData());
                  },
                );
              }
              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }
}
class SettingsView extends StatefulWidget {
  final String ip;
  const SettingsView({Key? key, required this.ip}) : super(key: key);

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {

  final SettingsViewModel _viewModelTem = instance<SettingsViewModel>();

  TextEditingController ipController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModelTem.setMyIp(widget.ip.trim().isEmpty? "1.1.1.1":widget.ip);
    ipController.text=widget.ip.trim().isEmpty?"1.1.1.1":widget.ip;

    _viewModelTem.outRedirect.listen((redirect) async {
      if(!redirect){
        ApiUrls.URL = 'http://${ipController.text}';
        await StorageService()
            .write("URL", 'http://${ipController.text}');
        ApiUrls.BASE_URL = '${ApiUrls.URL}/api/';
        ApiUrls.BASE_URL_SIGNALR =
        '${ApiUrls.URL}/readsHub';
        launchToNewPage('http://${ipController.text}',isNewTab: false);
      }
    });
  }
  @override
  void dispose() {
    _viewModelTem.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color  :AppColors.whiteRalColor),
        borderRadius: BorderRadius.circular(10),
      ),
      child: BlocBuilder(
          bloc: BlocProvider.of<SettingsBloc>(context),
        builder: (context,state) {
          if (state is SettingsLoadError) {
            _viewModelTem.setIPError(true);
            return Padding(
              padding: const EdgeInsets.symmetric(
                  vertical: 8),
              child: SimpleErrorWidget(
                type: state.error.errorType,
                body: state.error.msg,
                backgroundColor:
                Colors.transparent,
                textColor: Colors.redAccent,
                canClose: false,
                tryAgainFunction: (){
                  _changeIp();
                },
              ),
            );
          }
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 400,
                height: 100,
                padding: const EdgeInsets.all(8),
                child: SimpleTextField(


                  textEditingController: ipController,
                  isPasswordField: false,
                  inputFormatters: <TextInputFormatter>[
                    MyInputFormatters.ipAddressInputFilter(),
                    LengthLimitingTextInputFormatter(15),
                    IpAddressInputFormatter() ],
                  textLabel: 'IP',
                  onChanged: (value) {
                    _viewModelTem.setIp(value);
                  },
                  textAlign: TextAlign.center,
                  decoration:  InputDecoration(
                    enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.whiteRalColor)),
                     // contentPadding: const EdgeInsets.only(bottom: 0),
                      focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: AppColors.primaryColor)),
                      disabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppColors.whiteRalColor)),
                      border:OutlineInputBorder(
                          borderSide: BorderSide(color: AppColors.whiteRalColor)) ,
                     // hintText: "IP",
                      hintStyle: TextStyle(color: AppColors.whiteRalColor),
                      errorStyle: const TextStyle(fontSize: 18),
                      labelText: "IP",
                      labelStyle:  TextStyle(fontSize: 24,color: AppColors.whiteRalColor)),
                ),
              ),
              const SizedBox(width: 5,),
          Container(
            padding: const EdgeInsets.only(top: 15),
            height: 75,
            width: 150,
            child: BlocBuilder(
                bloc: BlocProvider.of<SettingsBloc>(context),
                builder: (context, state) {
                  if (state is SettingsLoading) {
                    return const LoadingScreen(
                      withText: false,
                    );
                  }  else {
                    return _getControlButton();
                  }
                }),

          )]);
        }
      ),
    );
  }

  Widget _getControlButton() {
    return StreamBuilder<bool>(
        stream: _viewModelTem.outAreAllInputsValid,
        builder: (context, snapshot) {
          return SimpleButton(
            onPressed: (snapshot.data ?? false)
                ? () {
              _changeIp();
            }
                : null,
            backgroundColor: AppColors.accentColor,
            title: "Change",
          );
        });
  }

  void _changeIp() {
    _viewModelTem.save();
    BlocProvider.of<SettingsBloc>(context).add(
        SetSettingsData(
          ip: ipController.text));
  }
}

class IpAddressInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;

    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }

    int dotCounter = 0;
    var buffer = StringBuffer();
    String ipField = "";

    for (int i = 0; i < text.length; i++) {
      if (dotCounter < 4) {
        if (text[i] != ".") {
          ipField += text[i];
          if (ipField.length < 3) {
            buffer.write(text[i]);
          } else if (ipField.length == 3) {
            if (int.parse(ipField) <= 255) {
              buffer.write(text[i]);
            } else {
              if (dotCounter < 3) {
                buffer.write(".");
                dotCounter++;
                buffer.write(text[i]);
                ipField = text[i];
              }
            }
          } else if (ipField.length == 4) {
            if (dotCounter < 3) {
              buffer.write(".");
              dotCounter++;
              buffer.write(text[i]);
              ipField = text[i];
            }
          }
        } else {
          if (dotCounter < 3) {
            buffer.write(".");
            dotCounter++;
            ipField = "";
          }
        }
      }
    }

    var string = buffer.toString();
    return newValue.copyWith(
        text: string,
        selection: TextSelection.collapsed(offset: string.length));
  }
}

class MyInputFormatters {
  static TextInputFormatter ipAddressInputFilter() {
    return FilteringTextInputFormatter.allow(RegExp("[0-9.]"));
  }
}