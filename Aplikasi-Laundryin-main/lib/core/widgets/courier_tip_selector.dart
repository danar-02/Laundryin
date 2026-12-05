import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_theme.dart';
import '../utils/format_rupiah.dart';

/// Reusable component allowing customers to select or input a tip amount for the courier.
class CourierTipSelector extends StatefulWidget {
  final int selectedTip;
  final ValueChanged<int> onTipChanged;
  final List<int> presets;
  final bool showHeader;
  final String? title;
  final String? subtitle;

  const CourierTipSelector({
    super.key,
    required this.selectedTip,
    required this.onTipChanged,
    this.presets = const [0, 2000, 5000, 10000, 20000],
    this.showHeader = true,
    this.title = 'Tip untuk Kurir',
    this.subtitle = '100% tip langsung diteruskan ke kurir penjemput/pengantar.',
  });

  @override
  State<CourierTipSelector> createState() => _CourierTipSelectorState();
}

class _CourierTipSelectorState extends State<CourierTipSelector> {
  bool _isCustomMode = false;
  late final TextEditingController _customController;

  @override
  void initState() {
    super.initState();
    final isPreset = widget.presets.contains(widget.selectedTip);
    _isCustomMode = !isPreset && widget.selectedTip > 0;
    _customController = TextEditingController(
      text: _isCustomMode ? widget.selectedTip.toString() : '',
    );
  }

  @override
  void didUpdateWidget(covariant CourierTipSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedTip != widget.selectedTip) {
      final isPreset = widget.presets.contains(widget.selectedTip);
      if (!isPreset && widget.selectedTip > 0) {
        _isCustomMode = true;
        if (_customController.text != widget.selectedTip.toString()) {
          _customController.text = widget.selectedTip.toString();
        }
      } else if (isPreset) {
        _isCustomMode = false;
        _customController.clear();
      }
    }
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  void _handlePresetTap(int amount) {
    setState(() {
      _isCustomMode = false;
      _customController.clear();
    });
    widget.onTipChanged(amount);
  }

  void _handleCustomTap() {
    setState(() {
      _isCustomMode = true;
    });
    final parsed = int.tryParse(_customController.text.trim()) ?? 0;
    widget.onTipChanged(parsed);
  }

  void _handleCustomChanged(String value) {
    final clean = value.replaceAll(RegExp(r'[^0-9]'), '');
    final parsed = int.tryParse(clean) ?? 0;
    widget.onTipChanged(parsed);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showHeader) ...[
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                child: const Icon(
                  Icons.volunteer_activism_rounded,
                  size: 18,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title!,
                      style: AppTextTheme.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (widget.subtitle != null)
                      Text(
                        widget.subtitle!,
                        style: AppTextTheme.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
        ],

        // Presets Wrap
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            ...widget.presets.map((preset) {
              final isSelected = !_isCustomMode && widget.selectedTip == preset;
              final label = preset == 0 ? 'Tanpa Tip' : formatRupiah(preset);

              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _handlePresetTap(preset),
                  borderRadius: AppRadius.pillRadius,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryLight
                          : AppColors.surface,
                      borderRadius: AppRadius.pillRadius,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.border,
                        width: isSelected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Center(
                      widthFactor: 1.0,
                      heightFactor: 1.0,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (preset > 0 && isSelected) ...[
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                              color: AppColors.primaryDark,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            label,
                            style: AppTextTheme.captionMedium.copyWith(
                              color: isSelected
                                  ? AppColors.primaryDark
                                  : AppColors.textPrimary,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),

            // "Nominal Lain" button
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _handleCustomTap,
                borderRadius: AppRadius.pillRadius,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: _isCustomMode
                        ? AppColors.primaryLight
                        : AppColors.surface,
                    borderRadius: AppRadius.pillRadius,
                    border: Border.all(
                      color: _isCustomMode
                          ? AppColors.primary
                          : AppColors.border,
                      width: _isCustomMode ? 1.5 : 1.0,
                    ),
                  ),
                  child: Center(
                    widthFactor: 1.0,
                    heightFactor: 1.0,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_isCustomMode) ...[
                          const Icon(
                            Icons.edit_rounded,
                            size: 16,
                            color: AppColors.primaryDark,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          'Lainnya',
                          style: AppTextTheme.captionMedium.copyWith(
                            color: _isCustomMode
                                ? AppColors.primaryDark
                                : AppColors.textPrimary,
                            fontWeight: _isCustomMode
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        // Custom Amount Input Field (shown when "Lainnya" is active)
        if (_isCustomMode) ...[
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.inputRadius,
              border: Border.all(color: AppColors.primary),
            ),
            child: Row(
              children: [
                Text(
                  'Rp ',
                  style: AppTextTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _customController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      hintText: 'Contoh: 15000',
                      hintStyle: AppTextTheme.body.copyWith(
                        color: AppColors.textMuted,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    style: AppTextTheme.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    onChanged: _handleCustomChanged,
                  ),
                ),
                if (_customController.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    color: AppColors.textMuted,
                    onPressed: () {
                      _customController.clear();
                      widget.onTipChanged(0);
                    },
                  ),
              ],
            ),
          ),
        ],

        // Heartfelt note / confirmation text
        const SizedBox(height: AppSpacing.xs),
        Text(
          widget.selectedTip > 0
              ? 'Terima kasih atas apresiasimu! Kurir pasti senang! 🛵✨'
              : 'Kamu bisa memberikan tip kapan saja saat pesanan selesai.',
          style: AppTextTheme.caption.copyWith(
            color: widget.selectedTip > 0
                ? AppColors.primaryDark
                : AppColors.textMuted,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}
