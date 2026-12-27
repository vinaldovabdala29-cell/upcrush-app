import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EditableReplyCard extends StatelessWidget {
  const EditableReplyCard({
    super.key,
    required this.text,
    required this.copyLabel,
  });

  final String text;
  final String copyLabel;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: text));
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
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: copyLabel,
            onPressed: _copy,
            icon: const Icon(Icons.copy_outlined, color: Colors.black),
          ),
        ],
      ),
    );
  }
}
