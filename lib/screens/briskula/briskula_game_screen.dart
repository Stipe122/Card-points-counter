import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';

class BriskulaGameScreen extends StatefulWidget {
  final bool isTeam;
  final List<String> players;

  const BriskulaGameScreen({
    super.key,
    required this.isTeam,
    required this.players,
  });

  @override
  State<BriskulaGameScreen> createState() => _BriskulaGameScreenState();
}

class _BriskulaGameScreenState extends State<BriskulaGameScreen> {
  late List<int> _wins;
  final List<int> _rounds = [];
  final List<int> _dealer = [];
  int _currentDealer = 0;
  int? _winner;

  String get _label0 =>
      widget.isTeam ? '${widget.players[0]} & ${widget.players[1]}' : widget.players[0];
  String get _label1 =>
      widget.isTeam ? '${widget.players[2]} & ${widget.players[3]}' : widget.players[1];

  @override
  void initState() {
    super.initState();
    _wins = [0, 0];
  }

  void _addWin(int side) {
    if (_winner != null) return;
    setState(() {
      _dealer.add(_currentDealer);
      _rounds.add(side);
      _wins[side]++;
      _currentDealer = (_currentDealer + 1) % (widget.isTeam ? 4 : 2);
      if (_wins[side] >= 4) _winner = side;
    });
  }

  void _resetGame() {
    setState(() {
      _wins = [0, 0];
      _rounds.clear();
      _dealer.clear();
      _currentDealer = 0;
      _winner = null;
    });
  }

  String _dealerName(int idx) {
    if (widget.isTeam) {
      return widget.players[idx % 4];
    }
    return widget.players[idx % 2];
  }

  @override
  Widget build(BuildContext context) {
    final allPlayers = widget.isTeam ? 4 : 2;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.bg,
        title: Text('Briskula', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.textSecondary),
            onPressed: _resetGame,
            tooltip: 'Nova igra',
          )
        ],
      ),
      body: Column(
        children: [
          if (_winner != null)
            Container(
              width: double.infinity,
              color: AppTheme.accent.withOpacity(0.15),
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Center(
                child: Text(
                  '🏆  ${_winner == 0 ? _label0 : _label1} pobijedio!',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accent,
                  ),
                ),
              ),
            ),

          // Score cards
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                _ScoreCard(
                  name: _label0,
                  wins: _wins[0],
                  isWinner: _winner == 0,
                  onTap: _winner == null ? () => _addWin(0) : null,
                ),
                const SizedBox(width: 16),
                _ScoreCard(
                  name: _label1,
                  wins: _wins[1],
                  isWinner: _winner == 1,
                  onTap: _winner == null ? () => _addWin(1) : null,
                ),
              ],
            ),
          ),

          // Current dealer info
          if (_winner == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: Text(
                  'Runda ${_rounds.length + 1}  ·  Miješa: ${_dealerName(_currentDealer)}',
                  style: GoogleFonts.inter(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

          const SizedBox(height: 24),

          // Round history
          if (_rounds.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text(
                    'Povijest rundi',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _rounds.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final winner = _rounds[i] == 0 ? _label0 : _label1;
                  final dealer = _dealerName(_dealer[i]);
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'R${i + 1}',
                          style: GoogleFonts.inter(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            winner,
                            style: GoogleFonts.inter(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          'miješao: $dealer',
                          style: GoogleFonts.inter(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ] else
            const Spacer(),

          if (_winner != null)
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _resetGame,
                  child: const Text('Nova igra'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final String name;
  final int wins;
  final bool isWinner;
  final VoidCallback? onTap;

  const _ScoreCard({
    required this.name,
    required this.wins,
    required this.isWinner,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            color: isWinner
                ? AppTheme.accent.withOpacity(0.15)
                : AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isWinner ? AppTheme.accent : AppTheme.divider,
              width: isWinner ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Text(
                name,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isWinner ? AppTheme.accent : AppTheme.textPrimary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  4,
                  (i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < wins ? AppTheme.accent : AppTheme.surfaceHigh,
                        border: Border.all(
                          color: i < wins ? AppTheme.accent : AppTheme.divider,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (onTap != null)
                Text(
                  'Pritisni za pobjedu',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
