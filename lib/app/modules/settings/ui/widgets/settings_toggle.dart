import 'package:catracatv/app/ui/widgets/tv_button.dart';
import 'package:flutter/material.dart';

/// Opção de ligar e desligar. O texto já diz "sim" ou "não".
class SettingsToggle extends StatelessWidget {
  const SettingsToggle({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
  });

  final bool value;
  final String label;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => TvButton(
    icon: value ? Icons.check_box : Icons.check_box_outline_blank,
    label: label,
    onPressed: () => onChanged(!value),
  );
}
