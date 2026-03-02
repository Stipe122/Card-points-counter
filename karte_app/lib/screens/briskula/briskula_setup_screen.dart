import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/setup_widgets.dart';
import 'briskula_game_screen.dart';

class BriskulaSetupScreen extends StatefulWidget {
  const BriskulaSetupScreen({super.key});

  @override
  State<BriskulaSetupScreen> createState() => _BriskulaSetupScreenState();
}

class _BriskulaSetupScreenState extends State<BriskulaSetupScreen> {
  bool _isTeam = false;
  final List<TextEditingController> _controllers =
      List.generate(4, (_) => TextEditingController());

  List<String> get _activePlayers =>
      _isTeam ? _controllers.take(4).map((c) => c.text.trim()).toList()
               : _controllers.take(2).map((c) => c.text.trim()).toList();

  bool get _valid {
    final players = _activePlayers;
    return players.every((p) => p.isNotEmpty);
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

  void _start() {
    if (!_valid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Upiši sva imena')),
      );
      return;
    }
    final players = _activePlayers;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BriskulaGameScreen(
          isTeam: _isTeam,
          players: players,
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
        title: Text('Briskula', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SetupLabel('Način igre'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OptionButton(
                    label: '1v1',
                    selected: !_isTeam,
                    onTap: () => setState(() => _isTeam = false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OptionButton(
                    label: '2v2',
                    selected: _isTeam,
                    onTap: () => setState(() => _isTeam = true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            SetupLabel(_isTeam ? 'Igrači' : 'Igrači'),
            const SizedBox(height: 12),
            if (!_isTeam) ...[
              _nameField(_controllers[0], 'Igrač 1'),
              const SizedBox(height: 12),
              _nameField(_controllers[1], 'Igrač 2'),
            ] else ...[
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
            ],
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _start,
                child: const Text('Započni igru'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
