import 'package:material_ui/material_ui.dart';

class RequestUrlField extends StatefulWidget {
  final String url;
  final Function(String)? onChanged;
  final VoidCallback? onSendPressed;
  final bool isLoading;

  const RequestUrlField({
    super.key,
    required this.url,
    this.onChanged,
    this.isLoading = false,
    this.onSendPressed,
  });

  @override
  State<RequestUrlField> createState() => _RequestUrlFieldState();
}

class _RequestUrlFieldState extends State<RequestUrlField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    _controller = TextEditingController(text: widget.url);
    _controller.addListener(() => widget.onChanged?.call(_controller.text));

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      onEditingComplete: () => widget.onSendPressed?.call(),
      controller: _controller,
      decoration: InputDecoration(
        suffix: TextButton(
          onPressed: widget.onSendPressed,
          child: const Text('Send'),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }
}
