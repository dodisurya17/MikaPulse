import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../backup/presentation/widgets/local_backup_card.dart';
import '../../data/profile_media_image_service.dart';
import '../../data/profile_media_provider.dart';
import '../../data/profile_provider.dart';
import '../widgets/finance_reminder_card.dart';
import '../widgets/language_preference_card.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/profile_personalization_section.dart';

class _EditProfileNameDialog extends StatefulWidget {
  const _EditProfileNameDialog({
    required this.initialName,
    required this.strings,
  });

  final String initialName;
  final AppStrings strings;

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
    _controller.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return AlertDialog(
      title: Text(s.editDisplayName),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          focusNode: _nameFocusNode,
          maxLength: 50,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: s.displayNameLabel,
            hintText: s.displayNameHint,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return s.nameCannotBeEmpty;
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(s.save)),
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
    final strings = ref.read(appStringsProvider);
    final newName = await showDialog<String>(
      context: context,
      builder: (_) =>
          _EditProfileNameDialog(initialName: currentName, strings: strings),
    );

    if (newName == null || !context.mounted) return;

    try {
      await ref.read(profileRepositoryProvider).updateDisplayName(newName);
      if (!context.mounted) return;
      PulseToast.show(
        context,
        strings.displayNameUpdatedMsg,
        title: strings.profileUpdatedTitle,
      );
    } catch (error) {
      if (!context.mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: strings.profileUpdateFailedTitle,
      );
    }
  }

  Future<void> _openProfileEditor(
    BuildContext context,
    WidgetRef ref,
    String currentName,
  ) async {
    final strings = ref.read(appStringsProvider);
    final action = await showModalBottomSheet<_ProfileEditAction>(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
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
                    color: AppTheme.muted.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(strings.editProfile, style: AppTheme.sectionTitleStyle),
              const SizedBox(height: 10),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.photo_camera_back_outlined,
                  color: AppTheme.primary,
                ),
                title: Text(strings.changeProfilePhoto),
                subtitle: Text(strings.chooseAndCropPhoto),
                onTap: () => Navigator.of(
                  sheetContext,
                ).pop(_ProfileEditAction.changePhoto),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.edit_outlined,
                  color: AppTheme.primary,
                ),
                title: Text(strings.editDisplayName),
                subtitle: Text(strings.editDisplayNameSubtitle),
                onTap: () =>
                    Navigator.of(sheetContext).pop(_ProfileEditAction.editName),
              ),
            ],
          ),
        ),
      ),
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
    final strings = ref.read(appStringsProvider);
    final service = ref.read(profileMediaImageServiceProvider);
    final oldPath = ref.read(profileMediaProvider).avatarPath;
    String? newPath;
    var committed = false;

    try {
      newPath = await service.pickCropAndSave(
        filePrefix: 'profile-avatar',
        toolbarTitle: strings.cropProfilePhotoTitle,
        aspectRatio: 1,
        circleCrop: true,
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
        debugPrint('Old profile photo cleanup failed: $cleanupError');
      }
      if (!context.mounted) return;
      PulseToast.show(
        context,
        strings.profilePhotoUpdatedMsg,
        title: strings.profileUpdatedTitle,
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
        title: strings.profilePhotoFailedTitle,
      );
    }
  }

  Future<void> _changeBalanceBackground(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final strings = ref.read(appStringsProvider);
    final service = ref.read(profileMediaImageServiceProvider);
    final oldPath = ref.read(profileMediaProvider).balanceBackgroundPath;
    String? newPath;
    var committed = false;

    try {
      newPath = await service.pickCropAndSave(
        filePrefix: 'total-balance-background',
        toolbarTitle: strings.adjustBalanceBgTitle,
        aspectRatio: 2.08,
        circleCrop: false,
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
        strings.balanceBgUpdatedMsg,
        title: strings.appearanceUpdatedTitle,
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
        title: strings.balanceBgFailedTitle,
      );
    }
  }

  Future<void> _resetBalanceBackground(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final strings = ref.read(appStringsProvider);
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
        strings.defaultBgRestoredMsg,
        title: strings.appearanceRestoredTitle,
      );
    } catch (error) {
      if (!context.mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: strings.balanceBgRestoreFailedTitle,
      );
    }
  }

  Future<void> _changeBalanceContentAlignment(
    BuildContext context,
    WidgetRef ref,
    TotalBalanceContentAlignment alignment,
  ) async {
    final strings = ref.read(appStringsProvider);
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
        title: strings.layoutPrefFailedTitle,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final profileAsync = ref.watch(appProfileProvider);
    final profileMedia = ref.watch(profileMediaProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 100),
          children: [
            Text(strings.profileTitle, style: AppTheme.pageTitleStyle),
            const SizedBox(height: 5),
            Text(
              strings.profileSubtitle,
              style: const TextStyle(fontSize: 12, color: AppTheme.muted),
            ),
            const SizedBox(height: 24),
            profileAsync.when(
              loading: () => ProfileHeaderCard(
                name: strings.loadingProfile,
                subtitle: strings.personalFinance,
              ),
              error: (error, stackTrace) => ProfileHeaderCard(
                name: strings.profileUnavailable,
                subtitle: strings.personalFinance,
              ),
              data: (profile) {
                final name = profile?.displayName.trim() ?? '';
                return ProfileHeaderCard(
                  name: name.isEmpty ? strings.setDisplayName : name,
                  subtitle: strings.personalFinance,
                  initial: name.isEmpty
                      ? 'F'
                      : name.substring(0, 1).toUpperCase(),
                  avatarPath: profileMedia.avatarPath,
                  editTooltip: strings.editProfile,
                  onEdit: () => _openProfileEditor(context, ref, name),
                );
              },
            ),
            const SizedBox(height: 24),
            _SectionLabel(strings.personalization),
            const SizedBox(height: 12),
            TotalBalanceBackgroundCard(
              imagePath: profileMedia.balanceBackgroundPath,
              strings: strings,
              onChange: () => _changeBalanceBackground(context, ref),
              onReset: profileMedia.balanceBackgroundPath == null
                  ? null
                  : () => _resetBalanceBackground(context, ref),
            ),
            const SizedBox(height: 12),
            TotalBalanceLayoutCard(
              alignment: profileMedia.balanceAlignment,
              strings: strings,
              onChanged: (alignment) => unawaited(
                _changeBalanceContentAlignment(context, ref, alignment),
              ),
            ),
            const SizedBox(height: 28),
            _SectionLabel(strings.financialManagement),
            const SizedBox(height: 12),
            _ProfileMenuItem(
              icon: Icons.account_balance_wallet_outlined,
              title: strings.myWallets,
              subtitle: strings.manageWalletsMenuSubtitle,
              onTap: onOpenWallets,
            ),
            const SizedBox(height: 24),
            _SectionLabel(strings.dataAndBackup),
            const SizedBox(height: 12),
            const LocalBackupCard(),
            const SizedBox(height: 24),
            _SectionLabel(strings.preferences),
            const SizedBox(height: 12),
            const LanguagePreferenceCard(),
            const SizedBox(height: 10),
            _ProfileInfoItem(
              icon: Icons.currency_exchange_rounded,
              title: strings.currencyTitle,
              subtitle: strings.currencySubtitle,
            ),
            const SizedBox(height: 10),
            const FinanceReminderCard(),
            const SizedBox(height: 24),
            _SectionLabel(strings.about),
            const SizedBox(height: 12),
            _ProfileInfoItem(
              icon: Icons.account_balance_outlined,
              title: strings.appName,
              subtitle: strings.aboutSubtitle,
            ),
          ],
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
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: AppTheme.muted,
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
    return Material(
      color: AppTheme.surface,
      elevation: 4,
      shadowColor: AppTheme.shadowDark.withValues(alpha: 0.42),
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        child: _ProfileItemContent(
          icon: icon,
          title: title,
          subtitle: subtitle,
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: AppTheme.muted,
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
    return Material(
      color: AppTheme.surface,
      elevation: 4,
      shadowColor: AppTheme.shadowDark.withValues(alpha: 0.42),
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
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
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.primarySurface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppTheme.primary, size: 21),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 10, color: AppTheme.muted),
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
