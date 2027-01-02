import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/pulse_navigator.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/pulse_theme_provider.dart';
import '../../../backup/presentation/pages/backup_page.dart';
import '../../../demon_court/presentation/widgets/demon_court_profile_card.dart';
import '../../../my_bike/presentation/pages/my_bike_dashboard_page.dart';
import '../../../notifications/presentation/widgets/pulse_notification_settings_card.dart';
import '../../../../shared/widgets/pulse_style_backdrop.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../data/profile_provider.dart';
import '../../data/profile_media_provider.dart';
import '../../data/profile_media_image_service.dart';
import 'appearance_page.dart';

class _EditProfileNameDialog extends StatefulWidget {
  const _EditProfileNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditProfileNameDialog> createState() => _EditProfileNameDialogState();
}

class _EditProfileNameDialogState extends State<_EditProfileNameDialog> {
  late final TextEditingController _controller;
  final FocusNode _nameFocusNode = FocusNode();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);

    // Let the dialog finish its entrance transition before opening the IME.
    // This avoids animating the dialog and the Android keyboard at once.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        Future<void>.delayed(const Duration(milliseconds: 180), () {
          if (mounted) _nameFocusNode.requestFocus();
        }),
      );
    });
  }

  @override
  void dispose() {
    // The controller belongs to the dialog's State. It stays alive for the
    // entire route transition and is released only when the dialog is removed.
    _controller.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit profile name'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          focusNode: _nameFocusNode,
          maxLength: 50,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Display name',
            hintText: 'Enter your name',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Name cannot be empty.';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_controller.text.trim());
    }
  }
}

enum _ProfileEditAction { changePhoto, editName }

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key, required this.onOpenWallets});

  final VoidCallback onOpenWallets;

  Future<void> _editDisplayName(
    BuildContext context,
    WidgetRef ref,
    String currentName,
  ) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _EditProfileNameDialog(initialName: currentName),
    );

    if (newName == null || !context.mounted) return;

    try {
      await ref.read(profileRepositoryProvider).updateDisplayName(newName);
      if (!context.mounted) return;
      PulseToast.show(
        context,
        'Your display name has been updated.',
        title: 'Profile updated',
      );
    } catch (error) {
      if (!context.mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: 'Profile could not be updated',
      );
    }
  }

  Future<void> _openProfileEditor(
    BuildContext context,
    WidgetRef ref,
    String currentName,
  ) async {
    final tokens = context.pulseTheme;
    final action = await showModalBottomSheet<_ProfileEditAction>(
      context: context,
      backgroundColor: tokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final sheetTokens = sheetContext.pulseTheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: sheetTokens.muted.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text('Edit profile', style: sheetTokens.sectionTitleStyle),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.photo_camera_back_outlined,
                    color: sheetTokens.primaryText,
                  ),
                  title: const Text('Change profile photo'),
                  subtitle: const Text('Choose and crop a photo'),
                  onTap: () => Navigator.of(
                    sheetContext,
                  ).pop(_ProfileEditAction.changePhoto),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.edit_outlined,
                    color: sheetTokens.primaryText,
                  ),
                  title: const Text('Edit display name'),
                  subtitle: const Text('Change the name shown in PULSE'),
                  onTap: () => Navigator.of(
                    sheetContext,
                  ).pop(_ProfileEditAction.editName),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!context.mounted || action == null) return;

    switch (action) {
      case _ProfileEditAction.changePhoto:
        await _changeProfilePhoto(context, ref);
        break;
      case _ProfileEditAction.editName:
        await _editDisplayName(context, ref, currentName);
        break;
    }
  }

  Future<void> _changeProfilePhoto(BuildContext context, WidgetRef ref) async {
    final tokens = context.pulseTheme;
    final service = ref.read(profileMediaImageServiceProvider);
    final oldPath = ref.read(profileMediaProvider).avatarPath;
    String? newPath;
    var committed = false;

    try {
      newPath = await service.pickCropAndSave(
        filePrefix: 'profile-avatar',
        toolbarTitle: 'Crop profile photo',
        aspectRatio: 1,
        circleCrop: true,
        toolbarColor: tokens.background,
        toolbarWidgetColor: tokens.primaryText,
        backgroundColor: tokens.background,
      );
      if (newPath == null) return;
      if (!context.mounted) {
        await service.deleteManagedFile(newPath);
        return;
      }

      await ref.read(profileMediaProvider.notifier).setAvatarPath(newPath);
      committed = true;
      try {
        await service.deleteManagedFile(oldPath);
      } catch (cleanupError) {
        debugPrint('Old PULSE profile photo cleanup failed: $cleanupError');
      }
      if (!context.mounted) return;
      PulseToast.show(
        context,
        'Your profile photo has been updated.',
        title: 'Profile updated',
      );
    } catch (error) {
      if (!committed && newPath != null) {
        await service.deleteManagedFile(newPath);
      }
      if (!context.mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: 'Profile photo could not be updated',
      );
    }
  }

  void _openAppearancePage(BuildContext context) {
    unawaited(
      PulseNavigator.push<void>(
        context,
        routePath: PulseRoutes.appearance,
        fallbackBuilder: (_) => const AppearancePage(),
      ),
    );
  }

  void _openBackupPage(BuildContext context) {
    unawaited(
      PulseNavigator.push<void>(
        context,
        routePath: PulseRoutes.backup,
        fallbackBuilder: (_) => const BackupPage(),
      ),
    );
  }

  void _openMyBikePage(BuildContext context) {
    unawaited(
      PulseNavigator.push<void>(
        context,
        routePath: PulseRoutes.myBike,
        fallbackBuilder: (_) => const MyBikeDashboardPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final profileAsync = ref.watch(appProfileProvider);
    final profileMedia = ref.watch(profileMediaProvider);
    final activeThemeId = ref.watch(pulseThemeIdProvider);
    final activeStyleId = ref.watch(pulseInterfaceStyleIdProvider);
    final activeThemeName = PulseThemeCatalog.byId(activeThemeId).name;
    final activeStyleName = PulseInterfaceStyleCatalog.byId(activeStyleId).name;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: tokens.background,
      body: PulseStyleBackdrop(
        child: SafeArea(
          child: ListView(
            key: const PageStorageKey<String>('profile-list'),
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 100),
            children: [
              Text('Profile', style: tokens.pageTitleStyle),
              const SizedBox(height: 5),
              Text(
                'Manage your profile and money settings.',
                style: TextStyle(fontSize: 12, color: tokens.muted),
              ),
              const SizedBox(height: 24),
              profileAsync.when(
                loading: () => const _ProfileCard(name: 'Loading profile...'),
                error: (error, stackTrace) =>
                    const _ProfileCard(name: 'Profile unavailable'),
                data: (profile) {
                  final name = profile?.displayName.trim() ?? '';
                  return _ProfileCard(
                    name: name.isEmpty ? 'Set your display name' : name,
                    initial: name.isEmpty
                        ? 'P'
                        : name.substring(0, 1).toUpperCase(),
                    avatarPath: profileMedia.avatarPath,
                    onEdit: () => _openProfileEditor(context, ref, name),
                  );
                },
              ),
              const SizedBox(height: 14),
              const DemonCourtProfileCard(),
              const SizedBox(height: 20),
              const _SectionLabel('Personalization'),
              const SizedBox(height: 12),
              _ProfileMenuItem(
                icon: Icons.palette_outlined,
                title: 'Appearance',
                subtitle: '$activeThemeName · $activeStyleName',
                onTap: () => _openAppearancePage(context),
              ),
              const SizedBox(height: 24),
              const _SectionLabel('Financial management'),
              const SizedBox(height: 12),
              _ProfileMenuItem(
                icon: Icons.account_balance_wallet_outlined,
                title: 'My Wallets',
                subtitle: 'Manage cash, bank accounts, and e-wallets.',
                onTap: onOpenWallets,
              ),
              const SizedBox(height: 10),
              _ProfileMenuItem(
                icon: Icons.two_wheeler_rounded,
                title: 'My Bike',
                subtitle: 'Odometer checkpoints, GPS rides & maintenance.',
                onTap: () => _openMyBikePage(context),
              ),
              const SizedBox(height: 24),
              const _SectionLabel('Data & backup'),
              const SizedBox(height: 12),
              _ProfileMenuItem(
                icon: Icons.backup_outlined,
                title: 'Backup',
                subtitle: 'Cloud & local backup',
                onTap: () => _openBackupPage(context),
              ),
              const SizedBox(height: 24),
              const _SectionLabel('Preferences'),
              const SizedBox(height: 12),
              const _ProfileInfoItem(
                icon: Icons.currency_exchange_rounded,
                title: 'Currency',
                subtitle: 'Indonesian Rupiah (IDR)',
              ),
              const SizedBox(height: 10),
              const PulseNotificationSettingsCard(),
              const SizedBox(height: 24),
              const _SectionLabel('About'),
              const SizedBox(height: 12),
              const _ProfileInfoItem(
                icon: Icons.account_balance_outlined,
                title: 'PULSE',
                subtitle: 'Personal finance workspace | Version 1.0.2',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.name,
    this.initial = 'P',
    this.avatarPath,
    this.onEdit,
  });

  final String name;
  final String initial;
  final String? avatarPath;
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
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: tokens.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Personal Finance',
                  style: TextStyle(fontSize: 11, color: tokens.muted),
                ),
              ],
            ),
          ),
          if (onEdit != null)
            IconButton(
              tooltip: 'Edit profile',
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
          fontWeight: FontWeight.w500,
          color: tokens.primaryText,
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final style = tokens.style;
    final displayText = style.sectionTitleUppercase
        ? label.toUpperCase()
        : label;

    if (tokens.styleId == PulseInterfaceStyleId.flatDesign) {
      return Row(
        children: [
          Container(width: 4, height: 14, color: tokens.primary),
          const SizedBox(width: 8),
          Text(
            displayText,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: style.sectionTitleLetterSpacing,
              color: tokens.ink,
            ),
          ),
        ],
      );
    }

    return Text(
      displayText,
      style: TextStyle(
        fontSize: style.sectionTitleUppercase ? 10 : 12,
        fontWeight: FontWeight.w600,
        letterSpacing: style.sectionTitleLetterSpacing,
        color: tokens.muted,
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Container(
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          child: _ProfileItemContent(
            icon: icon,
            title: title,
            subtitle: subtitle,
            trailing: Icon(Icons.chevron_right_rounded, color: tokens.muted),
          ),
        ),
      ),
    );
  }
}

class _ProfileInfoItem extends StatelessWidget {
  const _ProfileInfoItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Container(
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: _ProfileItemContent(icon: icon, title: title, subtitle: subtitle),
    );
  }
}

class _ProfileItemContent extends StatelessWidget {
  const _ProfileItemContent({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: tokens.iconWellDecoration(
              fill: tokens.primarySurface,
              accentColor: tokens.primary,
              radius: 14,
            ),
            child: Icon(
              icon,
              color: tokens.iconWellForeground(tokens.primaryText),
              size: 21,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: tokens.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 10, color: tokens.muted),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}
