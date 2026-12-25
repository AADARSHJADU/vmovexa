import 'package:flutter/material.dart';
import '../../utils/tech_palette.dart';

/// Section card wrapper with an icon + title header + optional trailing badge.
class SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailingBadge;
  final Widget child;

  const SectionCard({
    super.key,
    required this.icon,
    required this.title,
    this.trailingBadge,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(icon, color: p.indigoText, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              if (trailingBadge != null) ...[
                const SizedBox(width: 8),
                trailingBadge!,
              ],
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/// Icon + label + slider + trailing value (Screen Brightness / Volume Level).
class SettingSliderRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final double value;
  final double min;
  final double max;
  final bool enabled;
  final ValueChanged<double> onChanged;
  final String valueLabel;

  const SettingSliderRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.min = 0.0,
    this.max = 100.0,
    this.enabled = true,
    required this.onChanged,
    required this.valueLabel,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return Row(
      children: [
        Icon(icon, color: enabled ? p.indigoText : p.textFaint, size: 16),
        const SizedBox(width: 8),
        SizedBox(
          width: 96,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: enabled ? p.textBody : p.textFaint,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: enabled ? p.indigo : p.textFaint,
              inactiveTrackColor: p.elevatedBg,
              thumbColor: enabled ? p.indigo : p.textFaint,
              overlayColor: p.indigo.withValues(alpha: 0.2),
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              onChanged: enabled ? onChanged : null,
            ),
          ),
        ),
        SizedBox(
          width: 44,
          child: Text(
            valueLabel,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: enabled ? p.textPrimary : p.textSubtle,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Icon + label + trailing compact dropdown, all in one row.
class SettingDropdownRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final double dropdownWidth;
  final String Function(String)? labelBuilder;

  const SettingDropdownRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.dropdownWidth = 150,
    this.labelBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return Row(
      children: [
        Icon(icon, color: p.indigoText, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.textBody, fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: dropdownWidth),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.inputBorder),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: items.contains(value) ? value : (items.isNotEmpty ? items.first : null),
                isExpanded: true,
                dropdownColor: p.cardBg,
                icon: Icon(Icons.keyboard_arrow_down, color: p.textSubtle, size: 18),
                style: TextStyle(color: p.textPrimary, fontSize: 12.5),
                items: items
                    .map(
                      (item) => DropdownMenuItem(
                        value: item,
                        child: Text(
                          labelBuilder != null ? labelBuilder!(item) : item,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Icon + label + subtitle + trailing toggle switch, all in one row.
class SettingToggleRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const SettingToggleRow({
    super.key,
    required this.icon,
    required this.label,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return Row(
      children: [
        Icon(icon, color: p.indigoText, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: p.textBody, fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: TextStyle(color: p.textSubtle, fontSize: 10),
                ),
              ],
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: Colors.white,
          activeTrackColor: p.indigo,
          inactiveThumbColor: p.textMuted,
          inactiveTrackColor: p.elevatedBg,
        ),
      ],
    );
  }
}


