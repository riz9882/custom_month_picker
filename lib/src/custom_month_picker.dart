import 'package:flutter/material.dart';

/// Default short month labels used when no custom list is provided.
const List<String> kDefaultMonthLabels = <String>[
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// Visual configuration for [CustomMonthPicker].
///
/// All colors are optional; any value left as `null` falls back to a sensible
/// default derived from the ambient [Theme] / [ColorScheme].
class CustomMonthPickerTheme {
  const CustomMonthPickerTheme({
    this.backgroundColor,
    this.primaryColor,
    this.titleColor,
    this.enabledTextColor,
    this.disabledTextColor,
    this.shadowColor,
    this.tileColor,
    this.borderRadius = 20.0,
    this.tileBorderRadius = 5.0,
    this.titleFontSize = 15.0,
    this.tileFontSize = 12.0,
    this.padding,
    this.tilePadding,
    this.gridSpacing = 10.0,
    this.tileAspectRatio,
  });

  /// Background color of the popup card. Defaults to [ColorScheme.surface].
  final Color? backgroundColor;

  /// Accent color used for the selected tile's text and shadow.
  /// Defaults to [ColorScheme.primary].
  final Color? primaryColor;

  /// Color of the popup title text.
  /// Defaults to [ColorScheme.onSurface].
  final Color? titleColor;

  /// Text color of an enabled (but unselected) month tile.
  /// Defaults to [ColorScheme.onSurface].
  final Color? enabledTextColor;

  /// Text color of a disabled month tile.
  /// Defaults to [ColorScheme.onSurface] with reduced opacity.
  final Color? disabledTextColor;

  /// Color of the soft shadow drawn around each unselected tile.
  /// Defaults to a translucent grey.
  final Color? shadowColor;

  /// Background color of each month tile.
  /// Defaults to [backgroundColor] (transparent over the card).
  final Color? tileColor;

  /// Outer border radius of the popup card.
  final double borderRadius;

  /// Border radius of each individual month tile.
  final double tileBorderRadius;

  /// Font size of the title text.
  final double titleFontSize;

  /// Font size of the month tile text.
  final double tileFontSize;

  /// Padding inside the popup card. If null, defaults to a value that adapts
  /// to the picker's compact/regular layout.
  final EdgeInsetsGeometry? padding;

  /// Padding around the inner grid. If null, a default vertical padding is
  /// used.
  final EdgeInsetsGeometry? tilePadding;

  /// Spacing (in logical pixels) between rows and columns of the grid.
  final double gridSpacing;

  /// Aspect ratio of each tile (width / height). If null, defaults to a value
  /// that adapts to the picker's compact/regular layout.
  final double? tileAspectRatio;
}

/// A material month-picker popup that displays the months in a grid and lets
/// the user pick one.
///
/// Months are positional: their index in [months] (0-based) maps to a calendar
/// month. To disable months past a certain point (e.g. future months in the
/// current year), set [enabledUpToIndex] to the **1-based** index of the last
/// enabled month. For example, `enabledUpToIndex: 5` enables Jan..May only.
///
/// The widget itself does not pop the surrounding route. Wrap or call it from
/// a dialog/route and pop in [onMonthSelected] if you need that behavior. The
/// helper [CustomMonthPicker.show] does this for you and returns the picked
/// month.
class CustomMonthPicker extends StatelessWidget {
  const CustomMonthPicker({
    super.key,
    this.months = kDefaultMonthLabels,
    this.selectedMonth,
    this.enabledUpToIndex,
    required this.onMonthSelected,
    this.title = 'Select a Month',
    this.crossAxisCount = 3,
    this.theme = const CustomMonthPickerTheme(),
    this.compact,
    this.horizontalMargin,
  });

  /// Labels shown in the grid, in display order. Defaults to
  /// [kDefaultMonthLabels] (`Jan`..`Dec`).
  final List<String> months;

  /// The currently selected month (must match one of [months]). When `null`
  /// no tile is highlighted.
  final String? selectedMonth;

  /// 1-based index of the last *enabled* month. Tiles whose 1-based index is
  /// greater than this value are shown disabled and ignore taps.
  ///
  /// Set to `null` (the default) to enable every month.
  final int? enabledUpToIndex;

  /// Called when the user taps an enabled month tile. The argument is the
  /// label of the tapped month (one of [months]).
  final ValueChanged<String> onMonthSelected;

  /// Title shown above the grid.
  final String title;

  /// Number of columns in the grid. Defaults to 3.
  final int crossAxisCount;

  /// Visual configuration.
  final CustomMonthPickerTheme theme;

  /// Whether to render with the compact (phone) layout or the regular
  /// (tablet) layout. When `null`, the layout is auto-detected based on the
  /// shortest side of the device (>= 600dp = regular).
  final bool? compact;

  /// Horizontal margin around the popup card. When `null`, a sensible default
  /// is used based on the [compact] state.
  final double? horizontalMargin;

  bool _isCompact(BuildContext context) {
    if (compact != null) return compact!;
    return MediaQuery.sizeOf(context).shortestSide < 600;
  }

  Color _background(BuildContext context) =>
      theme.backgroundColor ?? Theme.of(context).colorScheme.surface;
  Color _primary(BuildContext context) =>
      theme.primaryColor ?? Theme.of(context).colorScheme.primary;
  Color _titleColor(BuildContext context) =>
      theme.titleColor ?? Theme.of(context).colorScheme.onSurface;
  Color _enabledText(BuildContext context) =>
      theme.enabledTextColor ?? Theme.of(context).colorScheme.onSurface;
  Color _disabledText(BuildContext context) =>
      theme.disabledTextColor ??
      Theme.of(context).colorScheme.onSurface.withAlpha(80);
  Color _shadow(BuildContext context) =>
      theme.shadowColor ?? const Color(0x33808080);
  Color _tileColor(BuildContext context) =>
      theme.tileColor ?? _background(context);

  bool _isEnabled(int oneBasedIndex) {
    if (enabledUpToIndex == null) return true;
    return oneBasedIndex <= enabledUpToIndex!;
  }

  @override
  Widget build(BuildContext context) {
    final compact = _isCompact(context);
    final hMargin = horizontalMargin ?? (compact ? 30.0 : 180.0);
    final padding =
        theme.padding ?? EdgeInsets.all(compact ? 10.0 : 20.0);
    final tilePadding =
        theme.tilePadding ?? const EdgeInsets.symmetric(vertical: 10);
    final aspectRatio = theme.tileAspectRatio ?? (compact ? 2.3 : 3.0);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: hMargin),
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: padding,
            decoration: ShapeDecoration(
              color: _background(context),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(theme.borderRadius),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: theme.titleFontSize,
                    fontWeight: FontWeight.bold,
                    color: _titleColor(context),
                  ),
                ),
                Padding(
                  padding: tilePadding,
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: aspectRatio,
                      mainAxisSpacing: theme.gridSpacing,
                      crossAxisSpacing: theme.gridSpacing,
                    ),
                    itemCount: months.length,
                    itemBuilder: (context, index) {
                      final label = months[index];
                      final isSelected = selectedMonth == label;
                      final enabled = _isEnabled(index + 1);
                      return _MonthTile(
                        label: label,
                        isSelected: isSelected,
                        enabled: enabled,
                        primary: _primary(context),
                        shadow: _shadow(context),
                        tileColor: _tileColor(context),
                        enabledTextColor: _enabledText(context),
                        disabledTextColor: _disabledText(context),
                        borderRadius: theme.tileBorderRadius,
                        fontSize: theme.tileFontSize,
                        onTap: enabled ? () => onMonthSelected(label) : null,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Convenience helper that presents [CustomMonthPicker] as a modal dialog
  /// and resolves with the selected month label (or `null` if dismissed).
  static Future<String?> show(
    BuildContext context, {
    List<String> months = kDefaultMonthLabels,
    String? selectedMonth,
    int? enabledUpToIndex,
    String title = 'Select a Month',
    int crossAxisCount = 3,
    CustomMonthPickerTheme theme = const CustomMonthPickerTheme(),
    bool? compact,
    double? horizontalMargin,
    bool barrierDismissible = true,
    Color barrierColor = const Color(0x80000000),
  }) {
    return showGeneralDialog<String>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: barrierColor,
      pageBuilder: (dialogContext, _, __) {
        return CustomMonthPicker(
          months: months,
          selectedMonth: selectedMonth,
          enabledUpToIndex: enabledUpToIndex,
          title: title,
          crossAxisCount: crossAxisCount,
          theme: theme,
          compact: compact,
          horizontalMargin: horizontalMargin,
          onMonthSelected: (m) => Navigator.of(dialogContext).pop(m),
        );
      },
    );
  }
}

class _MonthTile extends StatelessWidget {
  const _MonthTile({
    required this.label,
    required this.isSelected,
    required this.enabled,
    required this.primary,
    required this.shadow,
    required this.tileColor,
    required this.enabledTextColor,
    required this.disabledTextColor,
    required this.borderRadius,
    required this.fontSize,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool enabled;
  final Color primary;
  final Color shadow;
  final Color tileColor;
  final Color enabledTextColor;
  final Color disabledTextColor;
  final double borderRadius;
  final double fontSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final selectedShadow = primary.withAlpha(200);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        decoration: BoxDecoration(
          color: tileColor,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: isSelected ? selectedShadow : shadow,
              blurRadius: 3,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected
                  ? primary
                  : (enabled ? enabledTextColor : disabledTextColor),
              fontSize: fontSize,
            ),
          ),
        ),
      ),
    );
  }
}
