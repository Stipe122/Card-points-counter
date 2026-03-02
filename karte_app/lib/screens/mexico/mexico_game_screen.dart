import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';

class MexicoGameScreen extends StatefulWidget {
  final List<String> players;

  const MexicoGameScreen({super.key, required this.players});

  @override
  State<MexicoGameScreen> createState() => _MexicoGameScreenState();
}

class _MexicoRound {
  final int dealerIndex;
  final int? callerIndex;
  final String? callValue;
  final List<int?> points; // null = dealer (doesn't play in 4p mode)
  final bool dealerPlays;

  _MexicoRound({
    required this.dealerIndex,
    required this.callerIndex,
    required this.callValue,
    required this.points,
    required this.dealerPlays,
  });
}

class _MexicoGameScreenState extends State<MexicoGameScreen> {
  final List<_MexicoRound> _rounds = [];
  int _currentDealer = 0;
  bool get _is4Player => widget.players.length == 4;
  late int _totalRounds;

  bool get _isGameOver => _rounds.length >= _totalRounds;

  @override
  void initState() {
    super.initState();
    _totalRounds = widget.players.length * 4;
  }

  List<int> get _totals {
    final totals = List.filled(widget.players.length, 0);
    for (final r in _rounds) {
      for (int i = 0; i < widget.players.length; i++) {
        if (r.points[i] != null) totals[i] += r.points[i]!;
      }
    }
    return totals;
  }

  void _openRoundEntry() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _MexicoRoundSheet(
        players: widget.players,
        dealerIndex: _currentDealer,
        is4Player: _is4Player,
        roundNum: _rounds.length + 1,
        onConfirm: (round) {
          setState(() {
            _rounds.add(round);
            _currentDealer = (_currentDealer + 1) % widget.players.length;
          });
          Navigator.pop(ctx);
        },
      ),
    );
  }

  void _resetGame() {
    setState(() {
      _rounds.clear();
      _currentDealer = 0;
    });
  }

  String _winnerText() {
    final t = _totals;
    final max = t.reduce((a, b) => a > b ? a : b);
    final idx = t.indexOf(max);
    return '${widget.players[idx]} pobijedio s $max bodova!';
  }

  @override
  Widget build(BuildContext context) {
    final totals = _totals;
    final roundsLeft = _totalRounds - _rounds.length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.bg,
        title: Text('Mexico', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.textSecondary),
            onPressed: _resetGame,
          )
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppTheme.surface,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
            child: Text(
              _isGameOver
                  ? 'Igra završena'
                  : 'Runda ${_rounds.length + 1} / $_totalRounds  ·  Miješa: ${widget.players[_currentDealer]}  ·  Ostalo: $roundsLeft',
              style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ),
          if (_isGameOver)
            Container(
              width: double.infinity,
              color: AppTheme.accent.withOpacity(0.15),
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                '🏆  ${_winnerText()}',
                style: GoogleFonts.inter(
                    fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.accent),
                textAlign: TextAlign.center,
              ),
            ),
          _MexicoTableHeader(players: widget.players),
          _MexicoTotalRow(players: widget.players, totals: totals),
          const Divider(color: AppTheme.divider, height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _rounds.length,
              itemBuilder: (_, i) {
                final r = _rounds[_rounds.length - 1 - i];
                final roundNum = _rounds.length - i;
                return _MexicoRoundRow(
                  round: r,
                  roundNum: roundNum,
                  players: widget.players,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isGameOver ? _resetGame : _openRoundEntry,
                child: Text(_isGameOver ? 'Nova igra' : 'Dodaj rundu'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MexicoTableHeader extends StatelessWidget {
  final List<String> players;
  const _MexicoTableHeader({required this.players});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.surfaceHigh,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          const SizedBox(width: 90),
          ...players.map((p) => Expanded(
                child: Text(p,
                    style: GoogleFonts.inter(
                        fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.accent),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              )),
        ],
      ),
    );
  }
}

class _MexicoTotalRow extends StatelessWidget {
  final List<String> players;
  final List<int> totals;
  const _MexicoTotalRow({required this.players, required this.totals});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      color: AppTheme.surface,
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text('Ukupno',
                style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textSecondary)),
          ),
          ...List.generate(players.length, (i) => Expanded(
                child: Text(
                  '${totals[i]}',
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: totals[i] < 0 ? AppTheme.negative : AppTheme.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
              )),
        ],
      ),
    );
  }
}

class _MexicoRoundRow extends StatelessWidget {
  final _MexicoRound round;
  final int roundNum;
  final List<String> players;

  const _MexicoRoundRow({
    required this.round,
    required this.roundNum,
    required this.players,
  });

  @override
  Widget build(BuildContext context) {
    String callInfo = '';
    if (round.callerIndex != null && round.callValue != null) {
      callInfo = '${players[round.callerIndex!]} zvao ${round.callValue}';
    } else {
      callInfo = 'nitko nije zvao';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.divider, width: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 90,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('R$roundNum',
                        style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary)),
                    Text('miješa: ${players[round.dealerIndex]}',
                        style: GoogleFonts.inter(fontSize: 10, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
              ...List.generate(players.length, (i) {
                final pts = round.points[i];
                final isDealer = i == round.dealerIndex && !round.dealerPlays;
                return Expanded(
                  child: isDealer
                      ? Center(
                          child: Text('✕',
                              style: GoogleFonts.inter(
                                  fontSize: 16, color: AppTheme.textSecondary)))
                      : Text(
                          pts != null ? '${pts >= 0 ? '+' : ''}$pts' : '-',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: (pts ?? 0) < 0 ? AppTheme.negative : AppTheme.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                );
              }),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(callInfo,
                style: GoogleFonts.inter(fontSize: 11, color: AppTheme.accentDim)),
          ),
        ],
      ),
    );
  }
}

// ---- ROUND ENTRY SHEET ----

class _MexicoRoundSheet extends StatefulWidget {
  final List<String> players;
  final int dealerIndex;
  final bool is4Player;
  final int roundNum;
  final void Function(_MexicoRound) onConfirm;

  const _MexicoRoundSheet({
    required this.players,
    required this.dealerIndex,
    required this.is4Player,
    required this.roundNum,
    required this.onConfirm,
  });

  @override
  State<_MexicoRoundSheet> createState() => _MexicoRoundSheetState();
}

class _MexicoRoundSheetState extends State<_MexicoRoundSheet> {
  int? _callerIndex;
  String? _callValue;

  List<int> get _playingIndices {
    if (widget.is4Player) {
      return List.generate(widget.players.length, (i) => i)
          .where((i) => i != widget.dealerIndex)
          .toList();
    }
    return List.generate(widget.players.length, (i) => i);
  }

  late Map<int, TextEditingController> _pointsCtrls;
  late Map<int, bool> _isNegative;

  static const _callOptions = ['5', '6', '7', '8', '9', '10', 'mexico'];

  @override
  void initState() {
    super.initState();
    _pointsCtrls = {for (final i in _playingIndices) i: TextEditingController(text: '0')};
    _isNegative = {for (final i in _playingIndices) i: false};
  }

  @override
  void dispose() {
    for (final c in _pointsCtrls.values) c.dispose();
    super.dispose();
  }

  // Always valid since fields have default '0'
  bool get _valid => true;

  void _confirm() {
    final points = List<int?>.filled(widget.players.length, null);
    for (final i in _playingIndices) {
      final raw = int.tryParse(_pointsCtrls[i]!.text) ?? 0;
      points[i] = _isNegative[i]! ? -raw : raw;
    }
    widget.onConfirm(_MexicoRound(
      dealerIndex: widget.dealerIndex,
      callerIndex: _callerIndex,
      callValue: _callValue,
      points: points,
      dealerPlays: !widget.is4Player,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final playing = _playingIndices;
    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text('Runda ${widget.roundNum}',
                    style: GoogleFonts.inter(
                        fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                const Spacer(),
                Text('Miješa: ${widget.players[widget.dealerIndex]}',
                    style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textSecondary)),
              ],
            ),
            const SizedBox(height: 24),

            // Caller selection
            Text('Tko je zvao?',
                style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textSecondary)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Chip(
                  label: 'Nitko',
                  selected: _callerIndex == null,
                  onTap: () => setState(() {
                    _callerIndex = null;
                    _callValue = null;
                  }),
                ),
                ...playing.map((i) => _Chip(
                      label: widget.players[i],
                      selected: _callerIndex == i,
                      onTap: () => setState(() {
                        _callerIndex = i;
                        _callValue = null;
                      }),
                    )),
              ],
            ),

            if (_callerIndex != null) ...[
              const SizedBox(height: 14),
              Text('Koliko je zvao?',
                  style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textSecondary)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _callOptions
                    .map((v) => _Chip(
                          label: v == 'mexico' ? 'Mexico' : v,
                          selected: _callValue == v,
                          onTap: () => setState(() => _callValue = v),
                          accent: v == 'mexico',
                        ))
                    .toList(),
              ),
            ],

            const SizedBox(height: 24),

            Text('Bodovi igrača',
                style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textSecondary)),
            const SizedBox(height: 12),
            ...playing.map((i) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _PointsRow(
                    name: widget.players[i],
                    controller: _pointsCtrls[i]!,
                    isNegative: _isNegative[i]!,
                    onToggleSign: () => setState(() {
                      _isNegative[i] = !_isNegative[i]!;
                    }),
                  ),
                )),

            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _confirm,
                child: const Text('Potvrdi rundu'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PointsRow extends StatelessWidget {
  final String name;
  final TextEditingController controller;
  final bool isNegative;
  final VoidCallback onToggleSign;

  const _PointsRow({
    required this.name,
    required this.controller,
    required this.isNegative,
    required this.onToggleSign,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(name,
              style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textPrimary),
              overflow: TextOverflow.ellipsis),
        ),
        GestureDetector(
          onTap: onToggleSign,
          child: Container(
            width: 40,
            height: 48,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: isNegative
                  ? AppTheme.negative.withOpacity(0.2)
                  : AppTheme.positive.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: isNegative ? AppTheme.negative : AppTheme.positive),
            ),
            child: Center(
              child: Text(
                isNegative ? '−' : '+',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: isNegative ? AppTheme.negative : AppTheme.positive,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(color: AppTheme.textPrimary),
            decoration: const InputDecoration(hintText: '0'),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool accent;

  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.accent = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = accent ? AppTheme.negative : AppTheme.accent;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.2) : AppTheme.surfaceHigh,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : AppTheme.divider),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? color : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}
