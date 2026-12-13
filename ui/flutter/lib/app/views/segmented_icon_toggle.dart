import 'dart:async';

import 'package:fluent_ui/fluent_ui.dart';

class SegmentedIconToggle extends StatefulWidget {
  final List<IconData> icons;
  final int? initialIndex;
  final bool allowDeselect;
  final double height;
  final double itemWidth;
  final double cornerRadius;
  final double iconSize;
  final Color? activeBgColor;
  final Color? inactiveBgColor;
  final Future<bool> Function(int? index)? cancelToggle;
  final FutureOr<void> Function(int? index)? onToggle;

  const SegmentedIconToggle({
    super.key,
    required this.icons,
    this.initialIndex,
    this.allowDeselect = false,
    this.height = 32,
    this.itemWidth = 50,
    this.cornerRadius = 4,
    this.iconSize = 16,
    this.activeBgColor,
    this.inactiveBgColor,
    this.cancelToggle,
    this.onToggle,
  });

  @override
  State<SegmentedIconToggle> createState() => _SegmentedIconToggleState();
}

class _SegmentedIconToggleState extends State<SegmentedIconToggle> {
  int? _currentIndex;
  bool _isToggling = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  void didUpdateWidget(covariant SegmentedIconToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialIndex != oldWidget.initialIndex) {
      _currentIndex = widget.initialIndex;
    }
  }

  Future<void> _handleTap(int index) async {
    if (_isToggling) return;

    final int? nextIndex;
    if (_currentIndex == index) {
      if (!widget.allowDeselect) return;
      nextIndex = null;
    } else {
      nextIndex = index;
    }

    _isToggling = true;
    try {
      if (widget.cancelToggle != null) {
        final cancelled = await widget.cancelToggle!(nextIndex);
        if (cancelled || !mounted) return;
      }

      setState(() {
        _currentIndex = nextIndex;
      });
      await widget.onToggle?.call(nextIndex);
    } finally {
      _isToggling = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = FluentTheme.of(context);
    final activeBg = widget.activeBgColor ?? theme.accentColor;
    final inactiveBg = widget.inactiveBgColor ?? theme.resources.controlFillColorSecondary;
    final dividerColor = theme.resources.dividerStrokeColorDefault;
    final radius = BorderRadius.circular(widget.cornerRadius);

    return ClipRRect(
      borderRadius: radius,
      child: Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: inactiveBg,
          borderRadius: radius,
          border: Border.all(color: theme.resources.controlStrokeColorDefault),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < widget.icons.length; i++) ...[
              if (i > 0) Container(width: 1, color: dividerColor),
              _buildSegment(
                context: context,
                theme: theme,
                index: i,
                icon: widget.icons[i],
                isSelected: _currentIndex == i,
                activeBg: activeBg,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSegment({
    required BuildContext context,
    required FluentThemeData theme,
    required int index,
    required IconData icon,
    required bool isSelected,
    required Color activeBg,
  }) {
    return HoverButton(
      onPressed: () => _handleTap(index),
      builder: (context, states) {
        final Color bgColor;
        if (isSelected) {
          bgColor = activeBg;
        } else if (states.isPressed) {
          bgColor = theme.resources.subtleFillColorTertiary;
        } else if (states.isHovered) {
          bgColor = theme.resources.subtleFillColorSecondary;
        } else {
          bgColor = Colors.transparent;
        }

        final iconColor = isSelected
            ? theme.resources.textOnAccentFillColorPrimary
            : theme.resources.textFillColorPrimary;

        return FocusBorder(
          focused: states.isFocused,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: widget.itemWidth,
            color: bgColor,
            alignment: Alignment.center,
            child: Icon(icon, size: widget.iconSize, color: iconColor),
          ),
        );
      },
    );
  }
}
