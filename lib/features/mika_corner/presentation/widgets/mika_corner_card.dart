import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:myfinance/app/theme/app_theme.dart';
import 'package:myfinance/features/mika_corner/domain/mika_corner_content.dart';
import 'package:myfinance/shared/widgets/mika_avatar.dart';

/// Kartu companion offline yang hanya muncul di Home.
class MikaCornerCard extends StatefulWidget {
  const MikaCornerCard({super.key, this.refreshTick = 0});

  /// Incremented by Home pull-to-refresh so Mika Corner reloads today's
  /// greeting and saved answer without requiring a ProviderScope dependency.
  final int refreshTick;

  @override
  State<MikaCornerCard> createState() => _MikaCornerCardState();
}

class _MikaCornerCardState extends State<MikaCornerCard>
    with WidgetsBindingObserver {
  static const List<String> _weekdays = <String>[
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];
  static const List<String> _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  DateTime _today = _dateOnly(DateTime.now());
  final TextEditingController _answerController = TextEditingController();
  final FocusNode _answerFocusNode = FocusNode();
  final GlobalKey _answerFieldKey = GlobalKey();
  Timer? _answerScrollTimer;
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  String? _savedAnswer;
  bool _isEditingAnswer = false;
  bool _isSavingAnswer = false;

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  String get _dateKey =>
      '${_today.year.toString().padLeft(4, '0')}'
      '${_today.month.toString().padLeft(2, '0')}'
      '${_today.day.toString().padLeft(2, '0')}';

  String get _answerPreferenceKey => 'mika_corner_answer_$_dateKey';

  String get _formattedDate =>
      '${_weekdays[_today.weekday - 1]}, ${_today.day} ${_months[_today.month - 1]}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _answerFocusNode.addListener(_scheduleAnswerFieldIntoView);
    _loadAnswer();
  }

  @override
  void didChangeMetrics() {
    _scheduleAnswerFieldIntoView();
  }

  void _scheduleAnswerFieldIntoView() {
    if (!_answerFocusNode.hasFocus) return;

    // Wait until the IME animation settles so this scroll runs once instead
    // of competing with every keyboard animation frame.
    _answerScrollTimer?.cancel();
    _answerScrollTimer = Timer(const Duration(milliseconds: 260), () {
      if (!mounted || !_answerFocusNode.hasFocus) return;

      final views = WidgetsBinding.instance.platformDispatcher.views;
      if (views.isEmpty || views.first.viewInsets.bottom == 0) return;

      final fieldContext = _answerFieldKey.currentContext;
      if (fieldContext == null) return;

      Scrollable.ensureVisible(
        fieldContext,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        alignment: 0.32,
        alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
      );
    });
  }

  @override
  void didUpdateWidget(covariant MikaCornerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTick != oldWidget.refreshTick) {
      _refreshForToday();
    }
  }

  void _refreshForToday() {
    final currentDate = _dateOnly(DateTime.now());
    if (currentDate != _today) {
      setState(() {
        _today = currentDate;
        _savedAnswer = null;
        _isEditingAnswer = false;
        _answerController.clear();
      });
    }
    _loadAnswer();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;

    final currentDate = _dateOnly(DateTime.now());
    if (currentDate == _today) {
      // Refresh the time-based greeting when the app returns to foreground.
      setState(() {});
      return;
    }

    setState(() {
      _today = currentDate;
      _savedAnswer = null;
      _isEditingAnswer = false;
      _answerController.clear();
    });
    _loadAnswer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _answerScrollTimer?.cancel();
    _answerFocusNode.removeListener(_scheduleAnswerFieldIntoView);
    _answerFocusNode.dispose();
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _loadAnswer() async {
    try {
      final preferenceKey = _answerPreferenceKey;
      final answer = await _preferences.getString(preferenceKey);
      if (!mounted || preferenceKey != _answerPreferenceKey) return;
      setState(() {
        _savedAnswer = answer;
        _answerController.text = answer ?? '';
      });
    } catch (error, stackTrace) {
      debugPrint('Memuat jawaban Mika gagal: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  void _startEditingAnswer() {
    _answerController.text = _savedAnswer ?? '';
    setState(() => _isEditingAnswer = true);
  }

  void _cancelEditingAnswer() {
    _answerController.text = _savedAnswer ?? '';
    setState(() => _isEditingAnswer = false);
  }

  Future<void> _saveAnswer() async {
    if (_isSavingAnswer) return;

    final answer = _answerController.text.trim();
    final preferenceKey = _answerPreferenceKey;
    setState(() => _isSavingAnswer = true);

    try {
      if (answer.isEmpty) {
        await _preferences.remove(preferenceKey);
      } else {
        await _preferences.setString(preferenceKey, answer);
      }
      if (!mounted || preferenceKey != _answerPreferenceKey) return;

      setState(() {
        _savedAnswer = answer.isEmpty ? null : answer;
        _isEditingAnswer = false;
      });
    } catch (error, stackTrace) {
      debugPrint('Menyimpan jawaban Mika gagal: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text('Jawabanmu belum bisa disimpan. Coba lagi, ya.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSavingAnswer = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final content = MikaCornerContent.forDate(_today);
    final now = DateTime.now();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: tokens.raisedDecoration(
        radius: AppTheme.radiusPanel,
        color: tokens.heroSurface,
        depth: 0.78,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: tokens.raisedDecoration(
                  radius: 12,
                  color: tokens.primarySurface,
                  depth: 0.45,
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: tokens.primaryText,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Mika's Corner",
                  style: TextStyle(
                    color: tokens.heroText,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                _formattedDate,
                style: TextStyle(
                  color: tokens.heroMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      MikaCornerContent.greetingForHour(now.hour),
                      style: TextStyle(
                        color: tokens.heroText,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      content.greeting,
                      style: TextStyle(
                        color: tokens.heroMuted,
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.primarySurface.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        content.activity,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: tokens.primaryText,
                          fontSize: 9,
                          height: 1.25,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              RepaintBoundary(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(scale: animation, child: child),
                  ),
                  child: MikaAvatar(
                    key: ValueKey<MikaExpression>(content.expression),
                    expression: content.expression,
                    width: 104,
                    height: 118,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            decoration: tokens.raisedDecoration(
              radius: 16,
              color: tokens.surface,
              depth: 0.42,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.question_answer_rounded,
                      size: 15,
                      color: tokens.categoryIconColor('shopping'),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'Pertanyaan iseng hari ini',
                      style: TextStyle(
                        color: tokens.ink,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  content.question,
                  style: TextStyle(
                    color: tokens.secondary,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                if (_isEditingAnswer) ...[
                  TextField(
                    key: _answerFieldKey,
                    controller: _answerController,
                    focusNode: _answerFocusNode,
                    maxLength: 180,
                    minLines: 2,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Tulis jawabanmu di sini...',
                      alignLabelWithHint: true,
                      isDense: true,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _isSavingAnswer
                            ? null
                            : _cancelEditingAnswer,
                        child: const Text('Batal'),
                      ),
                      const SizedBox(width: 5),
                      FilledButton.tonal(
                        onPressed: _isSavingAnswer ? null : _saveAnswer,
                        child: _isSavingAnswer
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Simpan'),
                      ),
                    ],
                  ),
                ] else
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _savedAnswer == null
                              ? 'Jawab pertanyaan kecil ini buat seru-seruan, yuk.'
                              : 'Jawabanmu: $_savedAnswer',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: tokens.muted, fontSize: 10),
                        ),
                      ),
                      TextButton(
                        onPressed: _startEditingAnswer,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 32),
                        ),
                        child: Text(_savedAnswer == null ? 'Jawab' : 'Ubah'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 17,
                color: tokens.warning,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fakta kecil',
                      style: TextStyle(
                        color: tokens.heroText,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      content.funFact,
                      style: TextStyle(
                        color: tokens.heroMuted,
                        fontSize: 10,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
            decoration: BoxDecoration(
              color: tokens.primarySurface.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.favorite_rounded,
                  size: 14,
                  color: tokens.primaryText,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    content.motivation,
                    style: TextStyle(
                      color: tokens.heroText,
                      fontSize: 10,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
