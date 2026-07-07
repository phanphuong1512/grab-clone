import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum GrabButtonType { primary, secondary, ghost }

/// Grab-branded button with primary, secondary, and ghost variants
class GrabButton extends StatelessWidget {
  const GrabButton({
    super.key,
    required this.onPressed,
    required this.text,
    this.type = GrabButtonType.primary,
    this.isLoading = false,
    this.icon,
    this.width,
  });

  final VoidCallback? onPressed;
  final String text;
  final GrabButtonType type;
  final bool isLoading;
  final IconData? icon;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: 48,
      child: switch (type) {
        GrabButtonType.primary => _buildPrimaryButton(),
        GrabButtonType.secondary => _buildSecondaryButton(),
        GrabButtonType.ghost => _buildGhostButton(),
      },
    );
  }

  Widget _buildPrimaryButton() {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.grabGreen,
        foregroundColor: AppColors.white,
        disabledBackgroundColor: AppColors.grey300,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: _buildChild(AppColors.white),
    );
  }

  Widget _buildSecondaryButton() {
    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.grabGreen,
        side: const BorderSide(color: AppColors.grabGreen),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: _buildChild(AppColors.grabGreen),
    );
  }

  Widget _buildGhostButton() {
    return TextButton(
      onPressed: isLoading ? null : onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.grabGreen,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: _buildChild(AppColors.grabGreen),
    );
  }

  Widget _buildChild(Color color) {
    if (isLoading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: color,
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(text),
        ],
      );
    }

    return Text(text);
  }
}
