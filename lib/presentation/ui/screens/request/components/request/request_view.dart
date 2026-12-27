import 'package:yetti_client/presentation/glass.dart';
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xff103f49), Color(0xff111c30), Color(0xff302655)]
              : const [Color(0xffbdece7), Color(0xffe6f0ff), Color(0xffd5caf9)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.layers_rounded, size: 25),
                const SizedBox(width: 8),
                Text('Yetti', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(width: 16),
                const Icon(Icons.chevron_right, size: 16),
                const SizedBox(width: 12),
                Expanded(child: Text(current.request.name, overflow: TextOverflow.ellipsis)),
              ],
            ),
            const SizedBox(height: 16),
            GlassPanel(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: RequestHeader(
                  state: current,
                  onUrlChanged: onUrlChanged,
                  onSendPressed: onSendPressed,
                  onMethodChanged: onMethodChanged,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: GlassPanel(
                      child: RequestSettingsView(request: current.request, onHeadersChange: onHeadersChanged),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: GlassPanel(
                      child: ResponseView(
                        state: current,
                        onResponseSave: onResponseSave,
                        onResponseClear: onResponseClear,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
