import 'package:flutter/material.dart';
import 'package:arena_soccer/utils/components/arena_text_field.dart';

/// Campo de texto para folhas/diálogos (ex.: `showArenaConfirm`): é dono do
/// próprio controlador, criado com [initialText] e descartado só quando a
/// folha sai da árvore. Quem abre a folha lê o valor por [onChanged] — nunca
/// criar o controlador fora e descartar depois do `await`: a folha ainda está
/// na animação de saída e o campo quebra (`_dependents.isEmpty`).
class ArenaDialogTextField extends StatefulWidget {
  final String initialText;
  final ValueChanged<String> onChanged;
  final String? labelText;
  final String? hintText;
  final TextInputType? keyboardType;
  final bool autofocus;

  const ArenaDialogTextField({
    super.key,
    this.initialText = '',
    required this.onChanged,
    this.labelText,
    this.hintText,
    this.keyboardType,
    this.autofocus = false,
  });

  @override
  State<ArenaDialogTextField> createState() => _ArenaDialogTextFieldState();
}

class _ArenaDialogTextFieldState extends State<ArenaDialogTextField> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ArenaTextField(
        controller: _controller,
        onChaged: widget.onChanged,
        labelText: widget.labelText,
        hintText: widget.hintText,
        keyboardType: widget.keyboardType,
        autofocus: widget.autofocus,
      );
}
