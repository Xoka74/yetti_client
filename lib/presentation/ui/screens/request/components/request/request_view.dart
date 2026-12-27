import 'package:yetti_client/presentation/ui/screens/request/bloc/request_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yetti_client/presentation/ui/screens/request/components/request/request_header.dart';
import 'package:yetti_client/presentation/ui/screens/request/components/request/request_settings_view.dart';
import 'package:yetti_client/presentation/ui/screens/request/components/response/response_view.dart';

class RequestView extends StatelessWidget {
  final RequestLoadedState state;
  final VoidCallback onSendPressed;
  final Function(String)? onUrlChanged;
  final Function(String?)? onMethodChanged;
  final Function(Map<String, String>) onHeadersChanged;
  final VoidCallback? onResponseSave;
  final VoidCallback? onResponseClear;

  const RequestView({
    super.key,
    required this.state,
    required this.onSendPressed,
    this.onUrlChanged,
    this.onMethodChanged,
    required this.onHeadersChanged,
    this.onResponseSave,
    this.onResponseClear,
  });

  @override
  Widget build(BuildContext context) {
    final current = state;
    return Column(
      children: [
        const SizedBox(height: 40),
        RequestHeader(
          state: current,
          onUrlChanged: onUrlChanged,
          onSendPressed: onSendPressed,
          onMethodChanged: onMethodChanged,
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: RequestSettingsView(
                  request: current.request,
                  onHeadersChange: onHeadersChanged,
                ),
              ),
              const VerticalDivider(width: 2),
              Expanded(
                child: ResponseView(
                  state: current,
                  onResponseSave: onResponseSave,
                  onResponseClear: onResponseClear,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
