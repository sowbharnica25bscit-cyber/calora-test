import 'package:material_ui/material_ui.dart';

import '../../core/theme/callora_accessibility.dart';
import '../../core/theme/callora_icons.dart';
import '../../core/theme/callora_spacing.dart';
import '../../core/theme/callora_theme.dart';

/// Standard labeled input field with accessible contrast and clear validation styling.
class CalloraTextField extends StatelessWidget {
  const CalloraTextField({
    super.key,
    required this.label,
    this.controller,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.obscureText = false,
    this.maxLines = 1,
    this.onChanged,
    this.validator,
  });

  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      maxLines: obscureText ? 1 : maxLines,
      onChanged: onChanged,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
        suffixIcon: suffixIcon,
      ),
    );
  }
}

/// Accessible search bar with clear button and 48dp minimum height.
class CalloraSearchField extends StatelessWidget {
  const CalloraSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    this.onClear,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: CalloraAccessibility.minTapTarget,
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: const Icon(CalloraIcons.search),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                    onClear?.call();
                  },
                ),
        ),
      ),
    );
  }
}

/// Accessible selectable filter pill chip used across Contacts, Alerts, and Community.
class CalloraFilterChip extends StatelessWidget {
  const CalloraFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    return FilterChip(
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: true,
      checkmarkColor: colors.onPrimaryContainer,
      avatar: icon == null || selected
          ? null
          : Icon(icon, size: 16, color: colors.textSecondary),
      label: Text(
        label,
        style: context.textTheme.labelMedium?.copyWith(
          color: selected ? colors.onPrimaryContainer : colors.textPrimary,
        ),
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      padding: const EdgeInsets.symmetric(
        horizontal: CalloraSpacing.xs,
        vertical: CalloraSpacing.xxs,
      ),
    );
  }
}
