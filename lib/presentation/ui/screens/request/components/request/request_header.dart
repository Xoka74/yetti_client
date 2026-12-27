import 'package:material_ui/material_ui.dart';
import 'package:yetti_client/domain/enums/http_method.dart';
import 'package:yetti_client/presentation/ui/screens/request/bloc/request_state.dart';
import 'package:yetti_client/presentation/ui/screens/request/components/request/request_url_field.dart';

class RequestHeader extends StatelessWidget {
  final RequestLoadedState state;
  final VoidCallback onSendPressed;
  final Function(String)? onUrlChanged;
  final Function(String?)? onMethodChanged;

  const RequestHeader({
    super.key,
    required this.state,
    required this.onSendPressed,
    this.onUrlChanged,
    this.onMethodChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            DropdownButton<String>(
              value: state.request.method.toUpperCase(),
              items: [
                ...HttpMethod.methods.map(
                  (method) => DropdownMenuItem(
                    value: method,
                    child: Text(method),
                  ),
                ),
              ],
              onChanged: onMethodChanged,
            ),
            Expanded(
              child: RequestUrlField(
                url: state.request.url,
                onChanged: onUrlChanged,
                onSendPressed: onSendPressed,
                isLoading: state is RequestPendingState,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
