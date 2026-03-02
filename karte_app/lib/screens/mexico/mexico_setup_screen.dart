import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/setup_widgets.dart';
import 'mexico_game_screen.dart';

class MexicoSetupScreen extends StatefulWidget {
  const MexicoSetupScreen({super.key});

  @override
  State<MexicoSetupScreen> createState() => _MexicoSetupScreenState();
}

class _MexicoSetupScreenState extends State<MexicoSetupScreen> {
  int? _playerCount;
  final List<TextEditingController> _controllers =
      List.generate(4, (_) => TextEditingController());

  bool get _canProceed {
    if (_playerCount == null) return false;
    return List.generate(_playerCount!, (i) => _controllers[i].text.trim())
        .every((n) => n.isNotEmpty);
  }

  void _start() {
    if (!_canProceed) return;
    final names = List.generate(_playerCount!, (i) => _controllers[i].text.trim());
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MexicoGameScreen(players: names),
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
        title: Text('Mexico', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SetupLabel('Broj igrača'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OptionButton(
                    label: '3 igrača',
                    selected: _playerCount == 3,
                    onTap: () => setState(() => _playerCount = 3),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OptionButton(
                    label: '4 igrača',
                    selected: _playerCount == 4,
                    onTap: () => setState(() => _playerCount = 4),
                  ),
                ),
              ],
            ),
            if (_playerCount != null) ...[
              const SizedBox(height: 32),
              SetupLabel('Imena igrača'),
              const SizedBox(height: 12),
            ...List.generate(
                _playerCount!,
                (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextField(
                    controller: _controllers[i],
                    style: const TextStyle(color: AppTheme.textPrimary),
                    decoration: InputDecoration(labelText: 'Igrač ${i + 1}'),
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _canProceed ? _start : null,
                child: const Text('Započni igru'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
