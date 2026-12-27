import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';

class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.name,
    required this.subtitle,
    this.initial = 'F',
    this.avatarPath,
    this.editTooltip,
    this.onEdit,
  });

  final String name;
  final String subtitle;
  final String initial;
  final String? avatarPath;
  final String? editTooltip;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(tokens.dynamicCardRadius),
            child: SizedBox(
              width: 54,
              height: 54,
              child: avatarPath == null
                  ? _ProfileInitial(initial: initial)
                  : Image.file(
                      File(avatarPath!),
                      fit: BoxFit.cover,
                      cacheWidth: 162,
                      errorBuilder: (context, error, stackTrace) =>
                          _ProfileInitial(initial: initial),
                    ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: tokens.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: tokens.muted),
                ),
              ],
            ),
          ),
          if (onEdit != null)
            IconButton(
              tooltip: editTooltip,
              onPressed: onEdit,
              icon: Icon(Icons.edit_outlined, color: tokens.primaryText),
            ),
        ],
      ),
    );
  }
}

class _ProfileInitial extends StatelessWidget {
  const _ProfileInitial({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Container(
      alignment: Alignment.center,
      color: tokens.primarySurface,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: tokens.primaryText,
        ),
      ),
    );
  }
}
