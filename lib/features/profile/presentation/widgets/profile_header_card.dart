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
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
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
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11, color: AppTheme.muted),
                ),
              ],
            ),
          ),
          if (onEdit != null)
            IconButton(
              tooltip: editTooltip,
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, color: AppTheme.primary),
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
    return Container(
      alignment: Alignment.center,
      color: AppTheme.primarySurface,
      child: Text(
        initial,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w500,
          color: AppTheme.primary,
        ),
      ),
    );
  }
}
