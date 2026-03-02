import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/setup_widgets.dart';
import 'treseta_game_screen.dart';

class TresetaSetupScreen extends StatefulWidget {
  const TresetaSetupScreen({super.key});

  @override
  State<TresetaSetupScreen> createState() => _TresetaSetupScreenState();
}

class _TresetaSetupScreenState extends State<TresetaSetupScreen> {
  // Step 0: više/manje, Step 1: broj igrača, Step 2: limit, Step 3: imena
  int _step = 0;
  bool? _viseManje; // true = više, false = manje
  int? _playerCount;
  int? _limit;
  bool _isTeam = false;

  final List<TextEditingController> _controllers =
      List.generate(5, (_) => TextEditingController());

  List<int> get _validPlayerCounts {
    if (_viseManje == true) return [2, 4]; // više: 1v1 or 2v2
    return [2, 3, 4, 5]; // manje: svak za sebe
  }

  bool get _canProceed {
    if (_step == 0) return _viseManje != null;
    if (_step == 1) return _playerCount != null;
    if (_step == 2) return _limit != null;
    if (_step == 3) {
      return List.generate(_playerCount!, (i) => _controllers[i].text.trim())
          .every((n) => n.isNotEmpty);
    }
    return false;
  }

  void _next() {
    if (_step == 1) {
      _isTeam = _viseManje == true && _playerCount == 4;
    }
    if (_step < 3) {
      setState(() => _step++);
    } else {
      _startGame();
    }
  }

  void _startGame() {
    final names = List.generate(_playerCount!, (i) => _controllers[i].text.trim());
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => TresetaGameScreen(
          players: names,
          isVise: _viseManje!,
          isTeam: _isTeam,
          limit: _limit!,
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.bg,
        title: Text('Treseta', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _step == 0 ? () => Navigator.pop(context) : () => setState(() => _step--),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress dots
            Row(
              children: List.generate(4, (i) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: i <= _step ? 20 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i <= _step ? AppTheme.accent : AppTheme.surfaceHigh,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              )),
            ),
            const SizedBox(height: 32),

            if (_step == 0) ..._buildStep0(),
            if (_step == 1) ..._buildStep1(),
            if (_step == 2) ..._buildStep2(),
            if (_step == 3) ..._buildStep3(),

            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _canProceed ? _next : null,
                child: Text(_step == 3 ? 'Započni igru' : 'Dalje'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildStep0() => [
        SetupLabel('Način igre'),
        const SizedBox(height: 20),
        OptionButton(
          label: 'U više',
          selected: _viseManje == true,
          onTap: () => setState(() => _viseManje = true),
        ),
        const SizedBox(height: 12),
        OptionButton(
          label: 'U manje',
          selected: _viseManje == false,
          onTap: () => setState(() => _viseManje = false),
        ),
      ];

  List<Widget> _buildStep1() {
    final counts = _validPlayerCounts;
    return [
      SetupLabel('Broj igrača'),
      if (_viseManje == true) ...[
        const SizedBox(height: 8),
        Text(
          'S 4 igrača možeš igrati 2v2',
          style: GoogleFonts.inter(color: AppTheme.textSecondary, fontSize: 13),
        ),
      ],
      const SizedBox(height: 20),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: counts.map((n) => SizedBox(
          width: (MediaQuery.of(context).size.width - 72) / 2,
          child: OptionButton(
            label: '$n igrača',
            selected: _playerCount == n,
            onTap: () => setState(() => _playerCount = n),
          ),
        )).toList(),
      ),
      if (_viseManje == true && _playerCount == 4) ...[
        const SizedBox(height: 20),
        SetupLabel('Format s 4 igrača'),
        const SizedBox(height: 12),
        OptionButton(
          label: '2v2 (timovi)',
          selected: _isTeam,
          onTap: () => setState(() => _isTeam = true),
        ),
        const SizedBox(height: 10),
        OptionButton(
          label: '1v1v1v1 (pojedinačno)',
          selected: !_isTeam,
          onTap: () => setState(() => _isTeam = false),
        ),
      ],
    ];
  }

  List<Widget> _buildStep2() => [
        SetupLabel('Igra se do'),
        const SizedBox(height: 20),
        ...([31, 41, 51].map((l) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: OptionButton(
            label: '$l bodova',
            selected: _limit == l,
            onTap: () => setState(() => _limit = l),
          ),
        ))),
      ];

  List<Widget> _buildStep3() {
    final isTeamMode = _viseManje == true && _isTeam && _playerCount == 4;
    return [
      SetupLabel('Imena igrača'),
      const SizedBox(height: 20),
      if (isTeamMode) ...[
        SetupLabel('Tim 1', small: true),
        const SizedBox(height: 8),
        _nameField(_controllers[0], 'Igrač 1'),
        const SizedBox(height: 10),
        _nameField(_controllers[1], 'Igrač 2'),
        const SizedBox(height: 20),
        SetupLabel('Tim 2', small: true),
        const SizedBox(height: 8),
        _nameField(_controllers[2], 'Igrač 3'),
        const SizedBox(height: 10),
        _nameField(_controllers[3], 'Igrač 4'),
      ] else
        ...List.generate(
          _playerCount!,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _nameField(_controllers[i], 'Igrač ${i + 1}'),
          ),
        ),
    ];
  }

  Widget _nameField(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(color: AppTheme.textPrimary),
      decoration: InputDecoration(labelText: label),
      textCapitalization: TextCapitalization.words,
      onChanged: (_) => setState(() {}),
    );
  }
}
