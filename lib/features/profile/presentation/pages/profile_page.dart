import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/pulse_theme_provider.dart';
import '../../../../core/notifications/mika_reminder_notification_service.dart';
import '../../../backup/presentation/widgets/pulse_backup_card.dart';
import '../../../backup/presentation/widgets/pulse_local_backup_card.dart';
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

  Future<void> _changeBalanceBackground(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final tokens = context.pulseTheme;
    final service = ref.read(profileMediaImageServiceProvider);
    final oldPath = ref.read(profileMediaProvider).balanceBackgroundPath;
    String? newPath;
    var committed = false;

    try {
      newPath = await service.pickCropAndSave(
        filePrefix: 'total-balance-background',
        toolbarTitle: 'Adjust Total Balance background',
        aspectRatio: 2.08,
        circleCrop: false,
        toolbarColor: tokens.background,
        toolbarWidgetColor: tokens.primaryText,
        backgroundColor: tokens.background,
      );
      if (newPath == null) return;
      if (!context.mounted) {
        await service.deleteManagedFile(newPath);
        return;
      }

      await ref
          .read(profileMediaProvider.notifier)
          .setBalanceBackgroundPath(newPath);
      committed = true;
      try {
        await service.deleteManagedFile(oldPath);
      } catch (cleanupError) {
        debugPrint(
          'Old Total Balance background cleanup failed: $cleanupError',
        );
      }
      if (!context.mounted) return;
      PulseToast.show(
        context,
        'Total Balance background has been updated.',
        title: 'Appearance updated',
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
        title: 'Background could not be updated',
      );
    }
  }

  Future<void> _resetBalanceBackground(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final service = ref.read(profileMediaImageServiceProvider);
    final oldPath = ref.read(profileMediaProvider).balanceBackgroundPath;

    try {
      await ref
          .read(profileMediaProvider.notifier)
          .setBalanceBackgroundPath(null);
      await service.deleteManagedFile(oldPath);
      if (!context.mounted) return;
      PulseToast.show(
        context,
        'The original Mika background is active again.',
        title: 'Appearance restored',
      );
    } catch (error) {
      if (!context.mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: 'Background could not be restored',
      );
    }
  }

  Future<void> _changeBalanceContentAlignment(
    BuildContext context,
    WidgetRef ref,
    TotalBalanceContentAlignment alignment,
  ) async {
    try {
      await ref
          .read(profileMediaProvider.notifier)
          .setBalanceAlignment(alignment);
    } catch (error) {
      if (!context.mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: 'Layout preference could not be saved',
      );
    }
  }

  void _openAppearancePage(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const AppearancePage()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final profileAsync = ref.watch(appProfileProvider);
    final profileMedia = ref.watch(profileMediaProvider);
    final activeThemeId = ref.watch(pulseThemeIdProvider);
    final activeThemeName = PulseThemeCatalog.byId(activeThemeId).name;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: tokens.background,
      body: SafeArea(
        child: ListView(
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
            const SizedBox(height: 24),
            const _SectionLabel('Personalization'),
            const SizedBox(height: 12),
            _ProfileMenuItem(
              icon: Icons.palette_outlined,
              title: 'Appearance',
              subtitle: activeThemeName,
              onTap: () => _openAppearancePage(context),
            ),
            const SizedBox(height: 12),
            _TotalBalanceBackgroundCard(
              imagePath: profileMedia.balanceBackgroundPath,
              onChange: () => _changeBalanceBackground(context, ref),
              onReset: profileMedia.balanceBackgroundPath == null
                  ? null
                  : () => _resetBalanceBackground(context, ref),
            ),
            const SizedBox(height: 12),
            _TotalBalanceLayoutCard(
              alignment: profileMedia.balanceAlignment,
              onChanged: (alignment) => unawaited(
                _changeBalanceContentAlignment(context, ref, alignment),
              ),
            ),
            const SizedBox(height: 28),
            const _SectionLabel('Financial management'),
            const SizedBox(height: 12),
            _ProfileMenuItem(
              icon: Icons.account_balance_wallet_outlined,
              title: 'My Wallets',
              subtitle: 'Manage cash, bank accounts, and e-wallets.',
              onTap: onOpenWallets,
            ),
            const SizedBox(height: 24),
            const _SectionLabel('Data & backup'),
            const SizedBox(height: 12),
            const PulseBackupCard(),
            const SizedBox(height: 12),
            const PulseLocalBackupCard(),
            const SizedBox(height: 24),
            const _SectionLabel('Preferences'),
            const SizedBox(height: 12),
            const _ProfileInfoItem(
              icon: Icons.currency_exchange_rounded,
              title: 'Currency',
              subtitle: 'Indonesian Rupiah (IDR)',
            ),
            const SizedBox(height: 10),
            const _MikaCornerNotificationCard(),
            const SizedBox(height: 10),
            const _MikaReminderCard(),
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

class _TotalBalanceBackgroundCard extends StatelessWidget {
  const _TotalBalanceBackgroundCard({
    required this.imagePath,
    required this.onChange,
    this.onReset,
  });

  final String? imagePath;
  final VoidCallback onChange;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 76,
                  height: 52,
                  child: imagePath == null
                      ? Image.asset(
                          pulseDefaultBalanceBackgroundAsset,
                          fit: BoxFit.cover,
                          alignment: Alignment.centerLeft,
                        )
                      : Image.file(
                          File(imagePath!),
                          fit: BoxFit.cover,
                          cacheWidth: 228,
                          errorBuilder: (context, error, stackTrace) =>
                              Image.asset(
                                pulseDefaultBalanceBackgroundAsset,
                                fit: BoxFit.cover,
                              ),
                        ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Balance background',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: tokens.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Choose, crop, and position your photo.',
                      style: TextStyle(fontSize: 10, color: tokens.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onChange,
              icon: const Icon(Icons.crop, size: 18),
              label: const Text('Choose & crop photo'),
            ),
          ),
          if (onReset != null) ...[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onReset,
                icon: const Icon(Icons.restart_alt_rounded, size: 17),
                label: const Text('Use Mika default'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TotalBalanceLayoutCard extends StatelessWidget {
  const _TotalBalanceLayoutCard({
    required this.alignment,
    required this.onChanged,
  });

  final TotalBalanceContentAlignment alignment;
  final ValueChanged<TotalBalanceContentAlignment> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Balance layout',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: tokens.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Choose how the balance information is aligned.',
            style: TextStyle(fontSize: 10, color: tokens.muted),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              _BalanceLayoutOption(
                label: 'Left',
                icon: Icons.format_align_left_rounded,
                selected: alignment == TotalBalanceContentAlignment.left,
                onTap: () => onChanged(TotalBalanceContentAlignment.left),
              ),
              const SizedBox(width: 8),
              _BalanceLayoutOption(
                label: 'Center',
                icon: Icons.format_align_center_rounded,
                selected: alignment == TotalBalanceContentAlignment.center,
                onTap: () => onChanged(TotalBalanceContentAlignment.center),
              ),
              const SizedBox(width: 8),
              _BalanceLayoutOption(
                label: 'Right',
                icon: Icons.format_align_right_rounded,
                selected: alignment == TotalBalanceContentAlignment.right,
                onTap: () => onChanged(TotalBalanceContentAlignment.right),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceLayoutOption extends StatelessWidget {
  const _BalanceLayoutOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: '$label alignment',
        child: Material(
          color: selected ? tokens.primarySurface : tokens.surface,
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(13),
            child: AnimatedContainer(
              duration: AppTheme.motionFast,
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: selected ? tokens.primaryText : tokens.line,
                  width: selected ? 1.3 : 0.8,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: selected ? tokens.primaryText : tokens.muted,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected ? tokens.primaryText : tokens.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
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
    return Text(
      label,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: context.pulseTheme.muted,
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
            decoration: BoxDecoration(
              color: tokens.primarySurface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: tokens.primaryText, size: 21),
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

class _MikaReminderCard extends StatefulWidget {
  const _MikaReminderCard();

  @override
  State<_MikaReminderCard> createState() => _MikaReminderCardState();
}

class _MikaReminderCardState extends State<_MikaReminderCard>
    with WidgetsBindingObserver {
  final MikaReminderNotificationService _service =
      MikaReminderNotificationService.instance;

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isSupported = true;
  bool _isReady = false;
  bool _isEnabled = false;
  bool _notificationsAllowed = false;
  bool _permissionDenied = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadStatus();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadStatus();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _loadStatus() async {
    try {
      final status = await _service.loadStatus();
      if (!mounted) return;
      setState(() {
        _isSupported = status.isSupported;
        _isReady = status.isReady;
        _isEnabled = status.isEnabled;
        _notificationsAllowed = status.notificationsAllowed;
        if (status.notificationsAllowed) {
          _permissionDenied = false;
        } else if (status.isEnabled) {
          _permissionDenied = true;
        }
        _isLoading = false;
      });
    } catch (error, stackTrace) {
      debugPrint('Loading Mika reminder status failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      setState(() {
        _isReady = false;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleToggle(bool enabled) async {
    setState(() => _isSaving = true);

    try {
      if (enabled) {
        final success = await _service.enableReminders();
        if (!success) {
          _permissionDenied = true;
          if (mounted) {
            PulseToast.show(
              context,
              'Allow notifications in Android settings to receive Mika reminders.',
              isError: true,
              title: 'Notifikasi dinonaktifkan',
            );
          }
        } else {
          _permissionDenied = false;
        }
      } else {
        await _service.disableReminders();
        _permissionDenied = false;
      }
    } catch (error) {
      _permissionDenied = enabled;
      if (mounted) {
        PulseToast.show(
          context,
          error.toString().replaceFirst('Exception: ', ''),
          isError: true,
          title: 'Reminder setting could not be updated',
        );
      }
    }

    await _loadStatus();
    if (mounted) setState(() => _isSaving = false);
  }

  Future<void> _openNotificationSettings() async {
    await _service.openNotificationSettings();
  }

  @override
  Widget build(BuildContext context) {
    final switchEnabled = !_isLoading && !_isSaving && _isSupported && _isReady;
    final showSettingsButton =
        _isSupported &&
        (_permissionDenied || (_isEnabled && !_notificationsAllowed));

    final description = !_isSupported
        ? 'Finance reminders are available on Android devices.'
        : !_isReady
        ? 'Layanan notifikasi tidak tersedia. Mulai ulang PULSE lalu coba lagi.'
        : _isEnabled && !_notificationsAllowed
        ? 'Reminders are enabled, but Android is blocking notifications.'
        : _isEnabled
        ? 'Mika will gently remind you to record your finances.'
        : 'Turn this on for gentle finance reminders from Mika.';

    final tokens = context.pulseTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: tokens.primarySurface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.notifications_active_outlined,
                  color: tokens.primaryText,
                  size: 21,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Finance reminders',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: tokens.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Daily finance reminders',
                      style: TextStyle(fontSize: 10, color: tokens.muted),
                    ),
                  ],
                ),
              ),
              if (_isLoading || _isSaving)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Switch.adaptive(
                  value: _isEnabled,
                  onChanged: switchEnabled ? _handleToggle : null,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: TextStyle(fontSize: 11, color: tokens.muted),
          ),
          if (_isSupported && _isReady) ...[
            const SizedBox(height: 5),
            Text(
              '07:00 | 15:00 | 23:00 | Local device time',
              style: TextStyle(
                fontSize: 10,
                color: tokens.primaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (showSettingsButton) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _openNotificationSettings,
                icon: const Icon(Icons.settings_outlined, size: 16),
                label: const Text('Buka pengaturan notifikasi'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MikaCornerNotificationCard extends StatefulWidget {
  const _MikaCornerNotificationCard();

  @override
  State<_MikaCornerNotificationCard> createState() =>
      _MikaCornerNotificationCardState();
}

class _MikaCornerNotificationCardState
    extends State<_MikaCornerNotificationCard>
    with WidgetsBindingObserver {
  final MikaReminderNotificationService _service =
      MikaReminderNotificationService.instance;

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isSupported = true;
  bool _isReady = false;
  bool _isEnabled = true;
  bool _notificationsAllowed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadStatus();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _loadStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _loadStatus() async {
    try {
      final status = await _service.loadCornerStatus();
      if (!mounted) return;
      setState(() {
        _isSupported = status.isSupported;
        _isReady = status.isReady;
        _isEnabled = status.isEnabled;
        _notificationsAllowed = status.notificationsAllowed;
        _isLoading = false;
      });
    } catch (error, stackTrace) {
      debugPrint('Loading Mika Corner notification status failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      setState(() {
        _isReady = false;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleToggle(bool enabled) async {
    setState(() => _isSaving = true);
    try {
      if (enabled) {
        final success = await _service.enableCornerNotifications();
        if (!success && mounted) {
          PulseToast.show(
            context,
            'Izinkan notifikasi di pengaturan Android untuk menerima pesan kecil dari Mika.',
            isError: true,
            title: 'Notifikasi dinonaktifkan',
          );
        }
      } else {
        await _service.disableCornerNotifications();
      }
    } catch (error, stackTrace) {
      debugPrint('Updating Mika Corner notifications failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) {
        PulseToast.show(
          context,
          error.toString().replaceFirst('Exception: ', ''),
          isError: true,
          title: 'Pengaturan notifikasi gagal diperbarui',
        );
      }
    }

    await _loadStatus();
    if (mounted) setState(() => _isSaving = false);
  }

  Future<void> _openNotificationSettings() async {
    await _service.openNotificationSettings();
  }

  @override
  Widget build(BuildContext context) {
    final canToggle = !_isLoading && !_isSaving && _isSupported && _isReady;
    final showSettingsButton =
        _isSupported && _isEnabled && !_notificationsAllowed;

    final subtitle = !_isSupported
        ? 'Tersedia di perangkat Android.'
        : !_isReady
        ? 'Layanan notifikasi tidak tersedia. Mulai ulang PULSE lalu coba lagi.'
        : _isEnabled && !_notificationsAllowed
        ? 'Aktif di PULSE, tetapi diblokir oleh pengaturan Android.'
        : _isEnabled
        ? 'Mika mengirim 3-4 pesan kecil sepanjang hari.'
        : 'Aktifkan beberapa pesan kecil dari Mika setiap hari.';

    final tokens = context.pulseTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: tokens.primarySurface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: tokens.primaryText,
                  size: 21,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Notifikasi Mika's Corner",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: tokens.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pesan kecil dari Mika',
                      style: TextStyle(fontSize: 10, color: tokens.muted),
                    ),
                  ],
                ),
              ),
              if (_isLoading || _isSaving)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Switch.adaptive(
                  value: _isEnabled,
                  onChanged: canToggle ? _handleToggle : null,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(subtitle, style: TextStyle(fontSize: 11, color: tokens.muted)),
          if (_isSupported && _isReady) ...[
            const SizedBox(height: 5),
            Text(
              'Waktu acak: 08.00-21.00 | Jeda minimal 2,5 jam',
              style: TextStyle(
                fontSize: 10,
                color: tokens.primaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (showSettingsButton) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _openNotificationSettings,
                icon: const Icon(Icons.settings_outlined, size: 16),
                label: const Text('Buka pengaturan notifikasi'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
