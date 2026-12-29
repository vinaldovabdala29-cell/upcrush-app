import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';

/// Editing is explicit and only committed after the user confirms.
Future<String?> showReplyEditor(BuildContext context, String text) async {
  var draft = text;
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(appLang.ui(const {
        'en': 'Edit message', 'pt': 'Editar mensagem', 'de': 'Nachricht bearbeiten',
        'es': 'Editar mensaje', 'fr': 'Modifier le message', 'it': 'Modifica messaggio',
        'tr': 'Mesajı düzenle', 'pl': 'Edytuj wiadomość', 'ru': 'Изменить сообщение',
        'ar': 'تعديل الرسالة',
      })),
      content: TextFormField(
        initialValue: text,
        autofocus: true,
        minLines: 2,
        maxLines: 6,
        keyboardType: TextInputType.multiline,
        onChanged: (value) => draft = value,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(appLang.ui(const {
            'en': 'Cancel', 'pt': 'Cancelar', 'de': 'Abbrechen', 'es': 'Cancelar',
            'fr': 'Annuler', 'it': 'Annulla', 'tr': 'İptal', 'pl': 'Anuluj',
            'ru': 'Отмена', 'ar': 'إلغاء',
          })),
        ),
        TextButton(
          onPressed: () {
            final edited = draft.trim();
            if (edited.isNotEmpty) Navigator.pop(dialogContext, edited);
          },
          child: Text(appLang.ui(const {
            'en': 'Save', 'pt': 'Guardar', 'de': 'Speichern', 'es': 'Guardar',
            'fr': 'Enregistrer', 'it': 'Salva', 'tr': 'Kaydet', 'pl': 'Zapisz',
            'ru': 'Сохранить', 'ar': 'حفظ',
          })),
        ),
      ],
    ),
  );
}

class EditableReplyCard extends StatelessWidget {
  const EditableReplyCard({
    super.key,
    required this.text,
    required this.copyLabel,
    required this.onEdit,
  });

  final String text;
  final String copyLabel;
  final ValueChanged<String> onEdit;

  Future<void> _edit(BuildContext context) async {
    final edited = await showReplyEditor(context, text);
    if (context.mounted && edited != null && edited != text) onEdit(edited);
  }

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
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _edit(context),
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
