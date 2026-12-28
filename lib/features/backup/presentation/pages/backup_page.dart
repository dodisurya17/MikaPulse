import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../shared/widgets/pulse_style_backdrop.dart';
import '../widgets/pulse_backup_card.dart';
import '../widgets/pulse_local_backup_card.dart';

/// Dedicated Backup settings screen grouping Cloud Backup (Google Drive +
/// Automatic Daily Backup) and encrypted Local Backup & Restore.
class BackupPage extends StatelessWidget {
  const BackupPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;

    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        backgroundColor: tokens.styleId == PulseInterfaceStyleId.glassmorphism
            ? Colors.transparent
            : tokens.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Backup',
          style: TextStyle(
            fontSize: 20,
            fontWeight: tokens.style.titleFontWeight,
            color: tokens.ink,
          ),
        ),
      ),
      body: PulseStyleBackdrop(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: const [
              PulseBackupCard(),
              SizedBox(height: 14),
              PulseLocalBackupCard(),
            ],
          ),
        ),
      ),
    );
  }
}
