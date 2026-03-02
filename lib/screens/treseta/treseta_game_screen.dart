import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';

class TresetaGameScreen extends StatefulWidget {
  final List<String> players;
  final bool isVise;
  final bool isTeam;
  final int limit;

  const TresetaGameScreen({
    super.key,
    required this.players,
    required this.isVise,
    required this.isTeam,
    required this.limit,
  });

  @override
  State<TresetaGameScreen> createState() => _TresetaGameScreenState();
}

class _TresetaRound {
  final List<int> points;
  final List<int> akuzanje;
  final int dealer;
  _TresetaRound({required this.points, required this.akuzanje, required this.dealer});
}

class _TresetaGameScreenState extends State<TresetaGameScreen> {
  late List<String> _entities;
  late int _entityCount;
  late int _currentDealer;
  final List<_TresetaRound> _rounds = [];
  List<int>? _gameOver;

  @override
  void initState() {
    super.initState();
    if (widget.isTeam) {
      _entities = [
        '${widget.players[0]} & ${widget.players[1]}',
        '${widget.players[2]} & ${widget.players[3]}',
      ];
    } else {
      _entities = widget.players;
    }
    _entityCount = _entities.length;
    _currentDealer = 0;
  }

  List<int> get _totals {
    if (_rounds.isEmpty) return List.filled(_entityCount, 0);
    return List.generate(_entityCount, (i) {
      return _rounds.fold(0, (sum, r) => sum + r.points[i] + r.akuzanje[i]);
    });
  }

  bool _checkGameOver(List<int> totals) {
    return totals.any((t) => t >= widget.limit);
  }

  String _endGameText(List<int> totals) {
    if (widget.isVise) {
      final maxVal = totals.reduce((a, b) => a > b ? a : b);
      final idx = totals.indexOf(maxVal);
      return '🏆  ${_entities[idx]} pobijedio!';
    } else {
      final loserIdx = totals.indexWhere((t) => t >= widget.limit);
      return '💀  ${_entities[loserIdx]} izgubio!';
    }
  }

  void _openRoundEntry() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _RoundEntrySheet(
        entities: _entities,
        isVise: widget.isVise,
        dealerName: widget.players[_currentDealer % widget.players.length],
        onConfirm: (points, akuz) {
          Navigator.pop(ctx);
          _handleRoundResult(points, akuz);
        },
      ),
    );
  }

  void _handleRoundResult(List<int> points, List<int> akuz) {
    if (!widget.isVise) {
      final kaputIdx = points.indexWhere((p) => p == 11);
      if (kaputIdx != -1) {
        _showKaputDialog(kaputIdx, points, akuz);
        return;
      }
    }
    _addRound(points, akuz);
  }

  void _showKaputDialog(int kaputIdx, List<int> points, List<int> akuz) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Kaput! 🃏',
            style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: AppTheme.accent)),
        content: Text(
          '${_entities[kaputIdx]} je skupio svih 11 bodova!\n\nOdaberi kaznu:',
          style: GoogleFonts.inter(color: AppTheme.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              final newPoints = List<int>.from(points);
              final newAkuz = List<int>.from(akuz);
              newPoints[kaputIdx] = 0;
              newAkuz[kaputIdx] += -11;
              _addRound(newPoints, newAkuz);
            },
            child: Text('${_entities[kaputIdx]} −11',
                style: GoogleFonts.inter(color: AppTheme.negative, fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              final newPoints = List<int>.from(points);
              final newAkuz = List<int>.from(akuz);
              newPoints[kaputIdx] = 0;
              for (int i = 0; i < _entityCount; i++) {
                if (i != kaputIdx) newAkuz[i] += 11;
              }
              _addRound(newPoints, newAkuz);
            },
            child: Text('Ostali +11',
                style: GoogleFonts.inter(color: AppTheme.positive, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _addRound(List<int> points, List<int> akuz) {
    setState(() {
      _rounds.add(_TresetaRound(points: points, akuzanje: akuz, dealer: _currentDealer));
      _currentDealer = (_currentDealer + 1) % widget.players.length;
      final t = _totals;
      if (_checkGameOver(t)) _gameOver = t;
    });
  }

  void _resetGame() {
    setState(() {
      _rounds.clear();
      _currentDealer = 0;
      _gameOver = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final totals = _totals;
    final isOver = _gameOver != null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.bg,
        title: Text('Treseta', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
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
              isOver
                  ? 'Igra završena'
                  : 'Runda ${_rounds.length + 1}  ·  Miješa: ${widget.players[_currentDealer % widget.players.length]}',
              style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ),
          if (isOver)
            Container(
              width: double.infinity,
              color: widget.isVise
                  ? AppTheme.accent.withOpacity(0.15)
                  : AppTheme.negative.withOpacity(0.12),
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                _endGameText(totals),
                style: GoogleFonts.inter(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: widget.isVise ? AppTheme.accent : AppTheme.negative,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          _TableHeader(entities: _entities),
          _TotalRow(entities: _entities, totals: totals, limit: widget.limit, isVise: widget.isVise),
          const Divider(color: AppTheme.divider, height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _rounds.length,
              itemBuilder: (_, i) {
                final r = _rounds[_rounds.length - 1 - i];
                final roundNum = _rounds.length - i;
                final dealerName = widget.players[r.dealer % widget.players.length];
                return _RoundRow(
                  roundNum: roundNum,
                  dealerName: dealerName,
                  points: r.points,
                  akuzanje: r.akuzanje,
                  entities: _entities,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isOver ? _resetGame : _openRoundEntry,
                child: Text(isOver ? 'Nova igra' : 'Dodaj rundu'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  final List<String> entities;
  const _TableHeader({required this.entities});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.surfaceHigh,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const SizedBox(width: 60),
          ...entities.map((e) => Expanded(
                child: Text(e,
                    style: GoogleFonts.inter(
                        fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.accent),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              )),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  final List<String> entities;
  final List<int> totals;
  final int limit;
  final bool isVise;

  const _TotalRow({
    required this.entities,
    required this.totals,
    required this.limit,
    required this.isVise,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: AppTheme.surface,
      child: Row(
        children: [
          SizedBox(
              width: 60,
              child: Text('Ukupno',
                  style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textSecondary))),
          ...List.generate(entities.length, (i) {
            final isOver = totals[i] >= limit;
            return Expanded(
              child: Text(
                '${totals[i]}',
                style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: isOver
                      ? AppTheme.negative
                      : (totals[i] < 0 ? AppTheme.negative : AppTheme.textPrimary),
                ),
                textAlign: TextAlign.center,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _RoundRow extends StatelessWidget {
  final int roundNum;
  final String dealerName;
  final List<int> points;
  final List<int> akuzanje;
  final List<String> entities;

  const _RoundRow({
    required this.roundNum,
    required this.dealerName,
    required this.points,
    required this.akuzanje,
    required this.entities,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.divider, width: 0.5)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('R$roundNum',
                    style: GoogleFonts.inter(
                        fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                Text(dealerName,
                    style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          ...List.generate(entities.length, (i) {
            return Expanded(
              child: Column(
                children: [
                  Text(
                    '${points[i]}',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (akuzanje[i] != 0)
                    Text(
                      'akuz: ${akuzanje[i] >= 0 ? '+' : ''}${akuzanje[i]}',
                      style: GoogleFonts.inter(fontSize: 10, color: AppTheme.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ---- ROUND ENTRY SHEET ----

class _RoundEntrySheet extends StatefulWidget {
  final List<String> entities;
  final bool isVise;
  final String dealerName;
  final void Function(List<int> points, List<int> akuzanje) onConfirm;

  const _RoundEntrySheet({
    required this.entities,
    required this.isVise,
    required this.dealerName,
    required this.onConfirm,
  });

  @override
  State<_RoundEntrySheet> createState() => _RoundEntrySheetState();
}

class _RoundEntrySheetState extends State<_RoundEntrySheet> {
  late List<TextEditingController> _pointsCtrl;
  late List<TextEditingController> _akuzCtrl;

  @override
  void initState() {
    super.initState();
    _pointsCtrl = List.generate(widget.entities.length, (_) => TextEditingController());
    _akuzCtrl = List.generate(widget.entities.length, (_) => TextEditingController(text: '0'));
  }

  @override
  void dispose() {
    for (final c in [..._pointsCtrl, ..._akuzCtrl]) c.dispose();
    super.dispose();
  }

  int _sum() => _pointsCtrl.fold(0, (s, c) => s + (int.tryParse(c.text) ?? 0));

  bool get _valid => _sum() == 11;

  void _confirm() {
    final points = _pointsCtrl.map((c) => int.tryParse(c.text) ?? 0).toList();
    final akuz = _akuzCtrl.map((c) => int.tryParse(c.text) ?? 0).toList();
    widget.onConfirm(points, akuz);
  }

  @override
  Widget build(BuildContext context) {
    final sum = _sum();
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
                Text('Runda',
                    style: GoogleFonts.inter(
                        fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                const Spacer(),
                Text('Miješa: ${widget.dealerName}',
                    style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textSecondary)),
              ],
            ),
            const SizedBox(height: 20),
            Text('Bodovi',
                style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textSecondary)),
            const SizedBox(height: 12),
            Row(
              children: List.generate(widget.entities.length, (i) => Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i < widget.entities.length - 1 ? 10 : 0),
                  child: Column(
                    children: [
                      Text(widget.entities[i],
                          style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textSecondary),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _pointsCtrl[i],
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppTheme.textPrimary),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(hintText: '0'),
                      ),
                    ],
                  ),
                ),
              )),
            ),
            const SizedBox(height: 8),
            Text(
              'Suma: $sum / 11',
              style: GoogleFonts.inter(
                  fontSize: 13,
                  color: sum == 11 ? AppTheme.positive : AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            Text('akuzanje',
                style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textSecondary)),
            const SizedBox(height: 12),
            ...List.generate(widget.entities.length, (i) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _AkuzManualRow(
                name: widget.entities[i],
                controller: _akuzCtrl[i],
                isVise: widget.isVise,
              ),
            )),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _valid ? _confirm : null,
                child: const Text('Potvrdi rundu'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AkuzManualRow extends StatefulWidget {
  final String name;
  final TextEditingController controller;
  final bool isVise;

  const _AkuzManualRow({required this.name, required this.controller, required this.isVise});

  @override
  State<_AkuzManualRow> createState() => _AkuzManualRowState();
}

class _AkuzManualRowState extends State<_AkuzManualRow> {
  late bool _isNegative;

  @override
  void initState() {
    super.initState();
    _isNegative = !widget.isVise;
    widget.controller.text = '0';
  }

  void _toggleSign() {
    setState(() {
      _isNegative = !_isNegative;
      final raw = int.tryParse(widget.controller.text.replaceAll('-', '')) ?? 0;
      widget.controller.text = (raw == 0) ? '0' : (_isNegative ? '-$raw' : '$raw');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(widget.name,
              style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textPrimary),
              overflow: TextOverflow.ellipsis),
        ),
        GestureDetector(
          onTap: _toggleSign,
          child: Container(
            width: 40,
            height: 48,
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: _isNegative
                  ? AppTheme.negative.withOpacity(0.2)
                  : AppTheme.positive.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _isNegative ? AppTheme.negative : AppTheme.positive),
            ),
            child: Center(
              child: Text(
                _isNegative ? '−' : '+',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: _isNegative ? AppTheme.negative : AppTheme.positive,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: TextField(
            controller: widget.controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(color: AppTheme.textPrimary),
            onChanged: (val) {
              final num = int.tryParse(val) ?? 0;
              final result = (num == 0) ? '0' : (_isNegative ? '-$num' : '$num');
              if (widget.controller.text != result) {
                widget.controller.text = result;
                widget.controller.selection =
                    TextSelection.collapsed(offset: result.length);
              }
            },
            decoration: const InputDecoration(hintText: '0'),
          ),
        ),
      ],
    );
  }
}
