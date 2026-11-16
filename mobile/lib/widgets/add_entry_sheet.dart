import 'package:flutter/material.dart';
import '../services/suggestion_service.dart';
import '../theme/app_colors.dart';

Future<(String, double, double)?> showAddEntrySheet(
  BuildContext context, {
  required String title,
  required String historyKey,
}) {
  return showModalBottomSheet<(String, double, double)>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => _AddEntrySheet(title: title, historyKey: historyKey),
  );
}

class _AddEntrySheet extends StatefulWidget {
  final String title;
  final String historyKey;
  const _AddEntrySheet({required this.title, required this.historyKey});

  @override
  State<_AddEntrySheet> createState() => _AddEntrySheetState();
}

class _AddEntrySheetState extends State<_AddEntrySheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _projectedCtrl = TextEditingController();
  final _actualCtrl = TextEditingController();
  final _nameFocus = FocusNode();

  List<String> _history = [];
  List<String> _filtered = [];
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _nameCtrl.addListener(_onNameChanged);
    _nameFocus.addListener(_onFocusChanged);
  }

  Future<void> _loadHistory() async {
    final history = await SuggestionService.getHistory(widget.historyKey);
    if (mounted) setState(() => _history = history);
  }

  void _onNameChanged() {
    final text = _nameCtrl.text.toLowerCase();
    final filtered = text.isEmpty
        ? _history
        : _history.where((s) => s.toLowerCase().contains(text)).toList();
    setState(() {
      _filtered = filtered;
      _showSuggestions = _nameFocus.hasFocus && filtered.isNotEmpty;
    });
  }

  void _onFocusChanged() {
    setState(() => _showSuggestions = _nameFocus.hasFocus && _filtered.isNotEmpty);
  }

  void _pickSuggestion(String name) {
    _nameCtrl.text = name;
    _nameCtrl.selection = TextSelection.fromPosition(TextPosition(offset: name.length));
    setState(() => _showSuggestions = false);
    _nameFocus.unfocus();
  }

  @override
  void dispose() {
    _nameCtrl.removeListener(_onNameChanged);
    _nameFocus.removeListener(_onFocusChanged);
    _nameCtrl.dispose();
    _projectedCtrl.dispose();
    _actualCtrl.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 28),
      child: Form(
        key: _formKey,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Handle
          Center(
            child: Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(color: AppColors.surfaceHi, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(widget.title,
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            IconButton(
              icon: const Icon(Icons.close, color: AppColors.textMuted),
              onPressed: () => Navigator.pop(context),
            ),
          ]),
          const SizedBox(height: 16),

          // Name field + suggestions dropdown
          _nameField(),
          if (_showSuggestions) _suggestionsDropdown(),

          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _field(_projectedCtrl, 'Projected ₱', Icons.trending_flat, numeric: true)),
            const SizedBox(width: 12),
            Expanded(child: _field(_actualCtrl, 'Actual ₱', Icons.check_circle_outline, numeric: true)),
          ]),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentPurple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            onPressed: () async {
              if (!_formKey.currentState!.validate()) return;
              final name = _nameCtrl.text.trim();
              final nav = Navigator.of(context);
              await SuggestionService.addEntry(widget.historyKey, name);
              if (mounted) {
                nav.pop((
                  name,
                  double.tryParse(_projectedCtrl.text) ?? 0.0,
                  double.tryParse(_actualCtrl.text) ?? 0.0,
                ));
              }
            },
            child: const Text('Add', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
    );
  }

  Widget _nameField() {
    return TextFormField(
      controller: _nameCtrl,
      focusNode: _nameFocus,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: 'Name',
        labelStyle: const TextStyle(color: AppColors.textMuted),
        prefixIcon: const Icon(Icons.label_outline, color: AppColors.accentPurple, size: 20),
        suffixIcon: _history.isNotEmpty
            ? Icon(Icons.history, color: AppColors.textMuted.withAlpha(160), size: 18)
            : null,
        filled: true,
        fillColor: AppColors.surfaceHi,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(10),
            topRight: const Radius.circular(10),
            bottomLeft: Radius.circular(_showSuggestions ? 0 : 10),
            bottomRight: Radius.circular(_showSuggestions ? 0 : 10),
          ),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(10),
            topRight: const Radius.circular(10),
            bottomLeft: Radius.circular(_showSuggestions ? 0 : 10),
            bottomRight: Radius.circular(_showSuggestions ? 0 : 10),
          ),
          borderSide: const BorderSide(color: AppColors.accentPurple),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      ),
      validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
    );
  }

  Widget _suggestionsDropdown() {
    return Container(
      constraints: const BoxConstraints(maxHeight: 168),
      decoration: const BoxDecoration(
        color: AppColors.surfaceHi,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
        border: Border(
          left: BorderSide(color: AppColors.accentPurple),
          right: BorderSide(color: AppColors.accentPurple),
          bottom: BorderSide(color: AppColors.accentPurple),
        ),
      ),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 4),
        shrinkWrap: true,
        itemCount: _filtered.length,
        separatorBuilder: (_, __) => Divider(height: 1, color: AppColors.surface.withAlpha(180)),
        itemBuilder: (ctx, i) => InkWell(
          onTap: () => _pickSuggestion(_filtered[i]),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(children: [
              const Icon(Icons.history, color: AppColors.textMuted, size: 15),
              const SizedBox(width: 10),
              Text(_filtered[i], style: const TextStyle(color: Colors.white, fontSize: 14)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon, {bool numeric = false}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: numeric ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.textMuted),
        prefixIcon: Icon(icon, color: AppColors.accentPurple, size: 20),
        filled: true,
        fillColor: AppColors.surfaceHi,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.accentPurple),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      ),
      validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
    );
  }
}
