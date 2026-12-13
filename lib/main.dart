import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/common_widgets.dart';
import 'data/services/csv_storage_service.dart';
import 'features/shell/main_shell.dart';
import 'features/splash/splash_screen.dart';
import 'providers/habit_provider.dart';
import 'providers/inbox_provider.dart';
import 'providers/note_provider.dart';
import 'providers/quest_provider.dart';
import 'providers/reminder_provider.dart';
import 'providers/todo_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.bgPrimary,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const SoloLevelingApp());
}

class SoloLevelingApp extends StatelessWidget {
  const SoloLevelingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => QuestProvider()),
        ChangeNotifierProxyProvider<QuestProvider, HabitProvider>(
          create: (ctx) => HabitProvider(ctx.read<QuestProvider>()),
          update: (_, __, habit) => habit!,
          lazy: false,
        ),
        ChangeNotifierProxyProvider<QuestProvider, TodoProvider>(
          create: (ctx) => TodoProvider(ctx.read<QuestProvider>()),
          update: (_, __, todo) => todo!,
          lazy: false,
        ),
        ChangeNotifierProvider(create: (_) => ReminderProvider()),
        ChangeNotifierProvider(create: (_) => NoteProvider()),
        ChangeNotifierProvider(create: (_) => InboxProvider()),
      ],
      child: MaterialApp(
        title: 'Solo System',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const AppLoader(),
      ),
    );
  }
}

class AppLoader extends StatefulWidget {
  const AppLoader({super.key});

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader> {
  bool _splashDone = false;
  bool _initDone = false;
  bool _dialogsShown = false;
  PenaltyEscalationResult? _escalationResult;
  MigrationSummary? _migrationSummary;

  @override
  void initState() {
    super.initState();
    _runInit();
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _splashDone = true);
    });
  }

  Future<void> _runInit() async {
    final questProvider = context.read<QuestProvider>();
    final habitProvider = context.read<HabitProvider>();
    final todoProvider = context.read<TodoProvider>();
    final reminderProvider = context.read<ReminderProvider>();
    final noteProvider = context.read<NoteProvider>();
    final inboxProvider = context.read<InboxProvider>();

    // Init QuestProvider first so CSV storage & legacy SharedPreferences
    // migration complete before any other provider reads.
    final escalation = await questProvider.init();
    await Future.wait([
      habitProvider.init(),
      todoProvider.init(),
      reminderProvider.init(),
      noteProvider.init(),
      inboxProvider.init(),
    ]);

    if (mounted) {
      setState(() {
        _escalationResult = escalation;
        _migrationSummary = questProvider.migrationSummary;
        _initDone = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!(_splashDone && _initDone)) {
      return const SplashScreen();
    }

    if (!_dialogsShown) {
      _dialogsShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final migration = _migrationSummary;
        if (migration != null && migration.didMigrate && mounted) {
          await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => _MigrationDialog(summary: migration),
          );
        }
        if (!mounted) return;
        final escalation = _escalationResult;
        if (escalation != null && escalation.hadEscalations) {
          await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => _SystemWarningDialog(result: escalation),
          );
        }
      });
    }

    return const MainShell();
  }
}

class _MigrationDialog extends StatelessWidget {
  final MigrationSummary summary;
  const _MigrationDialog({required this.summary});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SystemLabel('[ DATA MIGRATED ]', color: AppColors.success),
          const SizedBox(height: 6),
          Text('Old Data Saved to CSV', style: AppTextStyles.heading2),
        ],
      ),
      content: Text(
        'Migrated ${summary.questsCount} quests, ${summary.habitsCount} habits, '
        '${summary.remindersCount} reminders'
        '${summary.hadHunter ? ', and your hunter profile' : ''} into '
        '${CsvStorageService.csvFileName}.\n\n'
        'Your old SharedPreferences copy was kept intact as a backup until you '
        'choose to clear it in Settings.',
        style: AppTextStyles.body,
      ),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Got it'),
        ),
      ],
    );
  }
}

class _SystemWarningDialog extends StatelessWidget {
  final PenaltyEscalationResult result;
  const _SystemWarningDialog({required this.result});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.danger, width: 1.4),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.dangerSoft,
                border: Border.all(color: AppColors.danger),
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.danger,
                size: 32,
              ),
            ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 14),
            const SystemLabel('[ SYSTEM ALERT ]', color: AppColors.danger),
            const SizedBox(height: 6),
            Text(
              'Penalties Updated',
              style: AppTextStyles.heading2.copyWith(color: AppColors.danger),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MiniChip(
                    label: 'Escalated',
                    value: '${result.escalatedCount}',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniChip(
                    label: 'XP Lost',
                    value: '-${result.totalXpLost}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Overdue tasks or penalties have been processed. Check your Quest Board.',
              style: AppTextStyles.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.danger.withAlpha(32),
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.danger),
                ),
                child: const Text('Acknowledged'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final String label;
  final String value;
  const _MiniChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.danger.withAlpha(70)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.danger,
            ),
          ),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
