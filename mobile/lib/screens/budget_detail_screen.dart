import 'package:flutter/material.dart';
import '../models/budget.dart';
import '../models/budget_summary.dart';
import '../models/income_entry.dart';
import '../models/saving_entry.dart';
import '../models/expense_category.dart';
import '../services/auth_service.dart';
import '../services/budget_service.dart';
import '../theme/app_colors.dart';
import '../widgets/entry_tile.dart';
import '../widgets/add_entry_sheet.dart';
import '../widgets/summary_card.dart';
import 'login_screen.dart';

class BudgetDetailScreen extends StatefulWidget {
  final Budget budget;
  final List<Budget> allBudgets;
  final void Function(Budget) onBudgetSwitch;
  final Future<void> Function() onBudgetListChanged;

  const BudgetDetailScreen({
    super.key,
    required this.budget,
    required this.allBudgets,
    required this.onBudgetSwitch,
    required this.onBudgetListChanged,
  });

  @override
  State<BudgetDetailScreen> createState() => _BudgetDetailScreenState();
}

class _BudgetDetailScreenState extends State<BudgetDetailScreen>
    with SingleTickerProviderStateMixin {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  late TabController _tabs;

  List<IncomeEntry> _income = [];
  List<SavingEntry> _savings = [];
  List<ExpenseCategory> _expenses = [];
  BudgetSummary? _summary;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this, initialIndex: 0);
    _load();
  }

  @override
  void didUpdateWidget(BudgetDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.budget.id != widget.budget.id) _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await BudgetService.loadBudget(widget.budget.id);
      if (!mounted) return;
      setState(() {
        _income   = data.income;
        _savings  = data.savings;
        _expenses = data.categories;
        _summary  = data.summary;
      });
    } on NotSignedInException {
      await AuthService.signOut();
      if (mounted) {
        Navigator.pushAndRemoveUntil(context,
            MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Could not load from Google Sheets: ${e.toString().replaceFirst('Exception: ', '')}'),
        ));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.bg,
      drawer: _BudgetDrawer(
        allBudgets: widget.allBudgets,
        activeBudgetId: widget.budget.id,
        onBudgetSwitch: widget.onBudgetSwitch,
        onBudgetListChanged: widget.onBudgetListChanged,
      ),
      body: Column(children: [
        _buildHeader(),
        _buildTabBar(),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.accentPurple))
              : TabBarView(
                  controller: _tabs,
                  children: [
                    _SummaryTab(summary: _summary),
                    _IncomeTab(budgetId: widget.budget.id, entries: _income, onChanged: _load),
                    _SavingsTab(budgetId: widget.budget.id, entries: _savings, onChanged: _load),
                    _ExpensesTab(budgetId: widget.budget.id, categories: _expenses, onChanged: _load),
                  ],
                ),
        ),
      ]),
    );
  }

  // ── Header ──────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    final now = DateTime.now();
    final isCurrentMonth =
        widget.budget.month == now.month && widget.budget.year == now.year;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2D1B69), Color(0xFF1A0E3D)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 130,
          child: Stack(children: [
            // Stars decoration
            const Positioned(top: 18, left: 130, child: Text('✦', style: TextStyle(color: Colors.white24, fontSize: 7))),
            const Positioned(top: 50, left: 190, child: Text('✦', style: TextStyle(color: Colors.white24, fontSize: 5))),
            const Positioned(top: 10, left: 220, child: Text('·', style: TextStyle(color: Colors.white38, fontSize: 12))),
            const Positioned(top: 75, left: 155, child: Text('✦', style: TextStyle(color: Colors.white24, fontSize: 5))),
            const Positioned(top: 30, right: 140, child: Text('✦', style: TextStyle(color: Colors.white24, fontSize: 6))),
            const Positioned(top: 85, right: 150, child: Text('·', style: TextStyle(color: Colors.white30, fontSize: 10))),
            // Moon
            const Positioned(top: 8, right: 85, child: Text('🌙', style: TextStyle(fontSize: 26))),
            // Panda
            const Positioned(bottom: -4, right: 6, child: Text('🐼', style: TextStyle(fontSize: 82))),
            // Title + controls
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  IconButton(
                    icon: const Icon(Icons.menu, color: Colors.white),
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                  const Text('🌸', style: TextStyle(fontSize: 17)),
                  const SizedBox(width: 4),
                  Text(
                    widget.budget.displayLabel,
                    style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.white60),
                    onPressed: _load,
                  ),
                ]),
                if (isCurrentMonth)
                  const Padding(
                    padding: EdgeInsets.only(left: 50),
                    child: Row(children: [
                      Text('Current Month', style: TextStyle(color: Color(0xFFB8A9D9), fontSize: 13)),
                      SizedBox(width: 5),
                      Text('✦', style: TextStyle(color: Color(0xFF9B8ECF), fontSize: 9)),
                    ]),
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  // ── Tab bar ─────────────────────────────────────────────────────────────────

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: AppColors.tabBg,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(4),
      child: TabBar(
        controller: _tabs,
        indicator: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(60), blurRadius: 4)],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textMuted,
        labelStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500),
        tabs: const [
          Tab(child: _TabItem(emoji: '🏠', label: 'Summary')),
          Tab(child: _TabItem(emoji: '🍃', label: 'Income')),
          Tab(child: _TabItem(emoji: '⭐', label: 'Savings')),
          Tab(child: _TabItem(emoji: '🛍️', label: 'Expenses')),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final String emoji;
  final String label;
  const _TabItem({required this.emoji, required this.label});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          Text(label),
        ],
      );
}

// ── Drawer ────────────────────────────────────────────────────────────────────

class _BudgetDrawer extends StatelessWidget {
  final List<Budget> allBudgets;
  final int activeBudgetId;
  final void Function(Budget) onBudgetSwitch;
  final Future<void> Function() onBudgetListChanged;

  const _BudgetDrawer({
    required this.allBudgets,
    required this.activeBudgetId,
    required this.onBudgetSwitch,
    required this.onBudgetListChanged,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monthNames = ['','January','February','March','April','May','June',
        'July','August','September','October','November','December'];

    return Drawer(
      backgroundColor: AppColors.bg,
      child: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2D1B69), AppColors.bg],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('🐼', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 8),
            const Text('Expense Tracker',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            Text('${monthNames[now.month]} ${now.year}',
                style: const TextStyle(color: AppColors.textSub, fontSize: 13)),
            if (AuthService.email != null) ...[
              const SizedBox(height: 6),
              Text('Synced to Google Sheets · ${AuthService.email}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
            ],
          ]),
        ),
        Expanded(
          child: ListView(padding: const EdgeInsets.symmetric(vertical: 8), children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text('BUDGETS', style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
            ),
            ...allBudgets.map((b) {
              final isActive = b.id == activeBudgetId;
              final isCurrent = b.month == now.month && b.year == now.year;
              return ListTile(
                leading: Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.accentPurple.withAlpha(50) : AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(monthNames[b.month].substring(0, 3),
                        style: TextStyle(color: isActive ? AppColors.accentPurple : AppColors.textSub, fontSize: 10, fontWeight: FontWeight.bold)),
                    Text('${b.year}',
                        style: TextStyle(color: isActive ? AppColors.accentPurple : AppColors.textMuted, fontSize: 9)),
                  ]),
                ),
                title: Text(b.displayLabel,
                    style: TextStyle(
                        color: isActive ? AppColors.accentPurple : Colors.white,
                        fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
                trailing: isCurrent
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.accentPurple.withAlpha(40),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('NOW', style: TextStyle(color: AppColors.accentPurple, fontSize: 10, fontWeight: FontWeight.bold)),
                      )
                    : null,
                onTap: () => onBudgetSwitch(b),
              );
            }),
          ]),
        ),
        const Divider(color: AppColors.surface, height: 1),
        ListTile(
          leading: const Icon(Icons.logout, color: AppColors.textMuted),
          title: const Text('Logout', style: TextStyle(color: AppColors.textMuted)),
          onTap: () async {
            await AuthService.signOut();
            if (context.mounted) {
              Navigator.pushAndRemoveUntil(context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
            }
          },
        ),
        const SizedBox(height: 8),
      ]),
    );
  }
}

// ── Summary Tab ───────────────────────────────────────────────────────────────

class _SummaryTab extends StatelessWidget {
  final BudgetSummary? summary;
  const _SummaryTab({this.summary});

  @override
  Widget build(BuildContext context) {
    if (summary == null) {
      return const Center(child: CircularProgressIndicator(color: AppColors.accentPurple));
    }
    final s = summary!;
    final savingsBadge = s.totalIncomeActual > 0
        ? '${s.pctIncomeSavedActual.toStringAsFixed(1)}%\nof income saved'
        : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: [
        KawaiiSummaryCard(
          title: 'Total Income',
          titleEmoji: '🐟',
          animal: '🐧',
          actual: s.totalIncomeActual,
          projected: s.totalIncomeProjected,
          cardBg: AppColors.incomeCard,
          cardBgLeft: AppColors.incomeBgLeft,
          titleColor: AppColors.incomeText,
          progressColor: AppColors.incomeProgress,
          progressStyle: ProgressStyle.wave,
        ),
        KawaiiSummaryCard(
          title: 'Savings Pot',
          titleEmoji: '🎋',
          animal: '🐼',
          actual: s.totalSavingsActual,
          projected: s.totalSavingsProjected,
          cardBg: AppColors.savingsCard,
          cardBgLeft: AppColors.savingsBgLeft,
          titleColor: AppColors.savingsText,
          progressColor: AppColors.savingsProgress,
          progressStyle: ProgressStyle.bamboo,
          badge: savingsBadge,
        ),
        KawaiiSummaryCard(
          title: 'Spending Trail',
          titleEmoji: '🛍️',
          animal: '🦫',
          actual: s.totalExpensesActual,
          projected: s.totalExpensesProjected,
          cardBg: AppColors.expensesCard,
          cardBgLeft: AppColors.expensesBgLeft,
          titleColor: AppColors.expensesText,
          progressColor: AppColors.expensesProgress,
          progressStyle: ProgressStyle.paws,
        ),
        KawaiiSummaryCard(
          title: 'Garden Growth (Income − Expenses)',
          titleEmoji: '🍃',
          animal: '🌿',
          actual: s.netActual,
          projected: s.netProjected,
          cardBg: AppColors.netCard,
          cardBgLeft: AppColors.netBgLeft,
          titleColor: AppColors.netText,
          progressColor: AppColors.netProgress,
          progressStyle: ProgressStyle.garden,
        ),
        const SizedBox(height: 8),
        _BottomSection(summary: s),
      ],
    );
  }
}

class _BottomSection extends StatelessWidget {
  final BudgetSummary summary;
  const _BottomSection({required this.summary});

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final vibeMessage = s.netActual > 0
        ? "Keep it up! You're building\namazing habits. 💜"
        : s.netActual == 0
            ? "You're balanced! Great\nfinancial discipline. ✨"
            : "Time to review spending!\nYou can do it! 💪";

    final onTrack = s.totalExpensesActual <= s.totalExpensesProjected;
    final hasSavings = s.totalSavingsActual > 0;

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('🌸 This Month\'s Vibes',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 8),
            Text(vibeMessage,
                style: const TextStyle(color: AppColors.textSub, fontSize: 11.5, height: 1.45)),
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.centerRight,
              child: Text('💜', style: TextStyle(fontSize: 22)),
            ),
          ]),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('🏅 Little Wins',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 8),
            if (hasSavings) const _WinItem(emoji: '🎋', text: 'Savings Streak\n3 months in a row! 🔥'),
            if (onTrack) const _WinItem(emoji: '⭐', text: 'On Track\nGreat job staying on track! 💜'),
            if (!hasSavings && !onTrack) const _WinItem(emoji: '💪', text: 'Keep Going!\nEvery peso counts! 🌱'),
          ]),
        ),
      ),
    ]);
  }
}

class _WinItem extends StatelessWidget {
  final String emoji;
  final String text;
  const _WinItem({required this.emoji, required this.text});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 26, height: 26,
            decoration: BoxDecoration(
              color: AppColors.surfaceHi,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Center(child: Text(emoji, style: const TextStyle(fontSize: 13))),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(text,
                style: const TextStyle(color: AppColors.textSub, fontSize: 11, height: 1.35)),
          ),
        ]),
      );
}

// ── Income Tab ────────────────────────────────────────────────────────────────

class _IncomeTab extends StatelessWidget {
  final int budgetId;
  final List<IncomeEntry> entries;
  final VoidCallback onChanged;
  const _IncomeTab({required this.budgetId, required this.entries, required this.onChanged});

  @override
  Widget build(BuildContext context) => _EntryList(
        label: 'Income',
        accentColor: AppColors.accentBlue,
        headerEmoji: '🍃',
        entries: entries
            .map((e) => EntryTile(name: e.name, projected: e.projected, actual: e.actual, difference: e.difference))
            .toList(),
        total: entries.fold(0.0, (s, e) => s + e.actual),
        onAddConfirmed: (name, projected, actual) async {
          await BudgetService.addIncomeEntry(budgetId, name, projected, actual);
          onChanged();
        },
      );
}

// ── Savings Tab ───────────────────────────────────────────────────────────────

class _SavingsTab extends StatelessWidget {
  final int budgetId;
  final List<SavingEntry> entries;
  final VoidCallback onChanged;
  const _SavingsTab({required this.budgetId, required this.entries, required this.onChanged});

  @override
  Widget build(BuildContext context) => _EntryList(
        label: 'Savings',
        accentColor: AppColors.accentGreen,
        headerEmoji: '⭐',
        entries: entries
            .map((e) => EntryTile(name: e.name, projected: e.projected, actual: e.actual, difference: e.difference))
            .toList(),
        total: entries.fold(0.0, (s, e) => s + e.actual),
        onAddConfirmed: (name, projected, actual) async {
          await BudgetService.addSavingEntry(budgetId, name, projected, actual);
          onChanged();
        },
      );
}

// ── Expenses Tab ──────────────────────────────────────────────────────────────

class _ExpensesTab extends StatelessWidget {
  final int budgetId;
  final List<ExpenseCategory> categories;
  final VoidCallback onChanged;
  const _ExpensesTab({required this.budgetId, required this.categories, required this.onChanged});

  ExpenseCategory? _find(String keyword) =>
      categories.where((c) => c.name.toLowerCase().contains(keyword)).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final fixed    = _find('fixed');
    final variable = _find('variable');
    final total    = categories.fold(0.0, (s, c) => s + c.items.fold(0.0, (si, i) => si + i.actual));

    return Column(children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.all(12), children: [
          if (fixed != null)
            _CategorySection(budgetId: budgetId, category: fixed, accentColor: const Color(0xFFFF6B6B), onChanged: onChanged),
          _SectionDivider(label: 'VARIABLE'),
          if (variable != null)
            _CategorySection(budgetId: budgetId, category: variable, accentColor: AppColors.accentYellow, onChanged: onChanged),
          const SizedBox(height: 80),
        ]),
      ),
      _TotalBar(label: 'Total Expenses', total: total, color: const Color(0xFFFF6B6B)),
    ]);
  }
}

class _SectionDivider extends StatelessWidget {
  final String label;
  const _SectionDivider({required this.label});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(children: [
          Expanded(child: Divider(color: AppColors.surface.withAlpha(200), height: 1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10, letterSpacing: 1.5)),
          ),
          Expanded(child: Divider(color: AppColors.surface.withAlpha(200), height: 1)),
        ]),
      );
}

class _CategorySection extends StatelessWidget {
  final int budgetId;
  final ExpenseCategory category;
  final Color accentColor;
  final VoidCallback onChanged;
  const _CategorySection({required this.budgetId, required this.category, required this.accentColor, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 3, height: 14, decoration: BoxDecoration(color: accentColor, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(category.name.toUpperCase(),
            style: TextStyle(color: accentColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
      ]),
      const SizedBox(height: 8),
      ...category.items.map((item) => EntryTile(
            name: item.name, projected: item.projected, actual: item.actual, difference: item.difference)),
      if (category.items.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text('No items yet', style: TextStyle(color: AppColors.textMuted.withAlpha(160), fontSize: 13)),
        ),
      const SizedBox(height: 8),
      SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () async {
            final result = await showAddEntrySheet(context, title: 'Add ${category.name} Item', historyKey: category.name.toLowerCase());
            if (result != null) {
              await BudgetService.addExpenseItem(category.id, result.$1, result.$2, result.$3);
              onChanged();
            }
          },
          icon: Icon(Icons.add, color: accentColor, size: 16),
          label: Text('Add ${category.name} Item', style: TextStyle(color: accentColor, fontSize: 13)),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: accentColor.withAlpha(80)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(vertical: 10),
          ),
        ),
      ),
      const SizedBox(height: 4),
    ]);
  }
}

// ── Shared entry list ─────────────────────────────────────────────────────────

class _EntryList extends StatelessWidget {
  final String label;
  final Color accentColor;
  final String headerEmoji;
  final List<Widget> entries;
  final double total;
  final Future<void> Function(String, double, double) onAddConfirmed;

  const _EntryList({
    required this.label,
    required this.accentColor,
    required this.headerEmoji,
    required this.entries,
    required this.total,
    required this.onAddConfirmed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
        child: Row(children: [
          Text(headerEmoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text('PROJECTED', style: TextStyle(color: accentColor, fontSize: 11, fontWeight: FontWeight.bold)),
          const Spacer(),
          Text('ACTUAL', style: TextStyle(color: accentColor, fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(width: 56),
          Text('DIFF', style: TextStyle(color: accentColor, fontSize: 11, fontWeight: FontWeight.bold)),
        ]),
      ),
      Divider(color: AppColors.surface.withAlpha(220), height: 1),
      Expanded(
        child: ListView(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), children: [
          ...entries,
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () async {
              final result = await showAddEntrySheet(context, title: 'Add $label', historyKey: label.toLowerCase());
              if (result != null) await onAddConfirmed(result.$1, result.$2, result.$3);
            },
            icon: Icon(Icons.add, color: accentColor, size: 17),
            label: Text('Add $label Item', style: TextStyle(color: accentColor)),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: accentColor.withAlpha(90)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(vertical: 11),
            ),
          ),
          const SizedBox(height: 72),
        ]),
      ),
      _TotalBar(label: 'Total $label', total: total, color: accentColor),
    ]);
  }
}

class _TotalBar extends StatelessWidget {
  final String label;
  final double total;
  final Color color;
  const _TotalBar({required this.label, required this.total, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        color: AppColors.surface,
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          Text('₱${total.toStringAsFixed(2)}',
              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
        ]),
      );
}
