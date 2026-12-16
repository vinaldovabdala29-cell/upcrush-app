import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EditableReplyCard extends StatefulWidget {
  const EditableReplyCard({
    super.key,
    required this.text,
    required this.copyLabel,
  });

  final String text;
  final String copyLabel;

  @override
  State<EditableReplyCard> createState() => _EditableReplyCardState();
}

class _EditableReplyCardState extends State<EditableReplyCard> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _controller.text));
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF2F2F2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Colors.black),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 0, 14),
              child: TextField(
                controller: _controller,
                minLines: 1,
                maxLines: 4,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
                decoration: const InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: widget.copyLabel,
            onPressed: _copy,
            icon: const Icon(Icons.copy_outlined, color: Colors.black),
          ),
        ],
      ),
    );
  }
}
