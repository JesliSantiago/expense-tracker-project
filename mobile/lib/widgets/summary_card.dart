import 'package:flutter/material.dart';

enum ProgressStyle { wave, bamboo, paws, garden }

class KawaiiSummaryCard extends StatelessWidget {
  final String title;
  final String titleEmoji;
  final String animal;
  final double actual;
  final double projected;
  final Color cardBg;
  final Color cardBgLeft;
  final Color titleColor;
  final Color progressColor;
  final ProgressStyle progressStyle;
  final String? badge;

  const KawaiiSummaryCard({
    super.key,
    required this.title,
    required this.titleEmoji,
    required this.animal,
    required this.actual,
    required this.projected,
    required this.cardBg,
    required this.cardBgLeft,
    required this.titleColor,
    required this.progressColor,
    this.progressStyle = ProgressStyle.wave,
    this.badge,
  });

  String _fmt(double v) {
    if (v.abs() >= 1000000) return '₱${(v / 1000000).toStringAsFixed(1)}M';
    if (v.abs() >= 1000)    return '₱${(v / 1000).toStringAsFixed(1)}k';
    return '₱${v.toStringAsFixed(0)}';
  }

  double get _ratio => projected > 0 ? (actual / projected).clamp(0.0, 1.0) : 0.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(40), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Animal section
              Container(
                width: 88,
                color: cardBgLeft,
                child: Center(
                  child: Text(animal, style: const TextStyle(fontSize: 54, height: 1.0)),
                ),
              ),
              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Text(titleEmoji, style: const TextStyle(fontSize: 14)),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(title, style: TextStyle(color: titleColor, fontWeight: FontWeight.bold, fontSize: 15)),
                        ),
                      ]),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('ACTUAL', style: TextStyle(color: titleColor.withAlpha(140), fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                            Text(_fmt(actual), style: TextStyle(color: titleColor, fontSize: 28, fontWeight: FontWeight.bold, height: 1.1)),
                          ]),
                          if (badge != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(200),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(badge!, textAlign: TextAlign.center,
                                  style: TextStyle(color: titleColor, fontSize: 9.5, fontWeight: FontWeight.w600, height: 1.3)),
                            ),
                          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            Text('PROJECTED', style: TextStyle(color: titleColor.withAlpha(140), fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                            Text(_fmt(projected), style: TextStyle(color: titleColor, fontSize: 18, fontWeight: FontWeight.w600, height: 1.1)),
                          ]),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _buildProgress(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgress() {
    switch (progressStyle) {
      case ProgressStyle.bamboo:  return _BambooProgress(ratio: _ratio, color: progressColor);
      case ProgressStyle.paws:    return _PawsProgress(ratio: _ratio, color: progressColor);
      case ProgressStyle.garden:  return _GardenProgress(ratio: _ratio, color: progressColor);
      case ProgressStyle.wave:    return _WaveProgress(ratio: _ratio, color: progressColor);
    }
  }
}

// ── Wave (Income) ─────────────────────────────────────────────────────────────

class _WaveProgress extends StatelessWidget {
  final double ratio;
  final Color color;
  const _WaveProgress({required this.ratio, required this.color});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 14,
        child: Stack(children: [
          Container(color: color.withAlpha(40)),
          FractionallySizedBox(
            widthFactor: ratio,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [color.withAlpha(180), color]),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// ── Bamboo segments (Savings) ─────────────────────────────────────────────────

class _BambooProgress extends StatelessWidget {
  final double ratio;
  final Color color;
  const _BambooProgress({required this.ratio, required this.color});

  @override
  Widget build(BuildContext context) {
    const segments = 10;
    final filled = (ratio * segments).round();
    return Row(
      children: List.generate(segments, (i) => Expanded(
        child: Container(
          height: 14,
          margin: const EdgeInsets.symmetric(horizontal: 1.5),
          decoration: BoxDecoration(
            color: i < filled ? color : color.withAlpha(45),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      )),
    );
  }
}

// ── Paw prints (Expenses) ─────────────────────────────────────────────────────

class _PawsProgress extends StatelessWidget {
  final double ratio;
  final Color color;
  const _PawsProgress({required this.ratio, required this.color});

  @override
  Widget build(BuildContext context) {
    const steps = 7;
    final filled = (ratio * steps).round();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ...List.generate(steps, (i) => Text('🐾',
            style: TextStyle(fontSize: 13, color: i < filled ? null : Colors.black.withAlpha(25)))),
        const Text('🚩', style: TextStyle(fontSize: 13)),
      ],
    );
  }
}

// ── Garden (NET) ──────────────────────────────────────────────────────────────

class _GardenProgress extends StatelessWidget {
  final double ratio;
  final Color color;
  const _GardenProgress({required this.ratio, required this.color});

  @override
  Widget build(BuildContext context) {
    const sprouts = 7;
    final grown = (ratio * sprouts).round();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ...List.generate(sprouts, (i) => Text(
            i < grown ? '🌱' : '·',
            style: TextStyle(fontSize: 14, color: i < grown ? null : color.withAlpha(80)),
          )),
          const Text('🌸', style: TextStyle(fontSize: 14)),
        ],
      ),
      const SizedBox(height: 4),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: ratio,
          minHeight: 7,
          backgroundColor: color.withAlpha(45),
          valueColor: AlwaysStoppedAnimation(color),
        ),
      ),
    ]);
  }
}
