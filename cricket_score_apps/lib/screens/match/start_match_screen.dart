import 'package:flutter/material.dart';
import '../../models/models.dart';
import 'match_scorer_screen.dart';

class StartMatchScreen extends StatefulWidget {
  final String? initialTeamA;
  final String? initialTeamB;
  final Function(MatchResultData)? onMatchComplete;

  const StartMatchScreen({super.key, this.initialTeamA, this.initialTeamB, this.onMatchComplete});

  @override
  State<StartMatchScreen> createState() => _StartMatchScreenState();
}

class _StartMatchScreenState extends State<StartMatchScreen> {
  final TextEditingController _teamAController = TextEditingController(text: "India");
  final TextEditingController _teamBController = TextEditingController(text: "Australia");
  final TextEditingController _oversController = TextEditingController(text: "5");
  final TextEditingController _playersController = TextEditingController(text: "11");
  final TextEditingController _stadiumController = TextEditingController(text: "Mirpur Stadium");

  List<Player> squadA = [];
  List<Player> squadB = [];
  Player? selectedStriker;
  Player? selectedNonStriker;
  Player? selectedBowler;

  @override
  void initState() {
    super.initState();
    if (widget.initialTeamA != null) _teamAController.text = widget.initialTeamA!;
    if (widget.initialTeamB != null) _teamBController.text = widget.initialTeamB!;
    _generateDefaultSquads();
  }
   
  void _generateDefaultSquads() {
    int count = int.tryParse(_playersController.text) ?? 11;
    squadA = List.generate(count, (i) => Player(name: "Player A${i+1}", id: "A$i"));
    squadB = List.generate(count, (i) => Player(name: "Player B${i+1}", id: "B$i"));
    if(squadA.length >= 2) {
      selectedStriker = squadA[0];
      selectedNonStriker = squadA[1];
    }
    if(squadB.isNotEmpty) {
      selectedBowler = squadB[0];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Match Setup"), backgroundColor: const Color(0xFF00695C), foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTextField(_teamAController, "Team A Name", Icons.flag),
            const SizedBox(height: 10),
            _buildTextField(_teamBController, "Team B Name", Icons.flag_outlined),
            const SizedBox(height: 10),
            Row(children: [
               Expanded(child: _buildTextField(_oversController, "Overs", Icons.timelapse, isNumber: true)),
               const SizedBox(width: 10),
               Expanded(child: _buildTextField(_playersController, "Players per Team", Icons.group, isNumber: true, onChanged: (_) => setState(() => _generateDefaultSquads()))),
            ]),
            const SizedBox(height: 10),
            _buildTextField(_stadiumController, "Stadium Name", Icons.stadium),
            const SizedBox(height: 20),
            
            const Text("Select Opening Players", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            _buildDropdown("Striker", squadA, selectedStriker, (p) => setState(() => selectedStriker = p)),
            _buildDropdown("Non-Striker", squadA, selectedNonStriker, (p) => setState(() => selectedNonStriker = p)),
            _buildDropdown("Opening Bowler", squadB, selectedBowler, (p) => setState(() => selectedBowler = p)),

            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                if (selectedStriker == null || selectedNonStriker == null || selectedBowler == null) return;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MatchScorerScreen(
                      teamA: _teamAController.text,
                      teamB: _teamBController.text,
                      maxOvers: int.tryParse(_oversController.text) ?? 5,
                      playersPerTeam: squadA.length,
                      strikerName: selectedStriker!.name,
                      nonStrikerName: selectedNonStriker!.name,
                      bowlerName: selectedBowler!.name,
                      stadium: _stadiumController.text,
                      initialSquadA: squadA,
                      initialSquadB: squadB,
                      onMatchComplete: widget.onMatchComplete,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00695C),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("START MATCH"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String label, IconData icon, {bool isNumber = false, Function(String)? onChanged}) {
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon), border: const OutlineInputBorder()),
      onChanged: onChanged,
    );
  }

  Widget _buildDropdown(String label, List<Player> squad, Player? selected, Function(Player?) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<Player>(
        value: selected,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        items: squad.map((p) => DropdownMenuItem(value: p, child: Text(p.name))).toList(),
        onChanged: onChanged,
      ),
    );
  }
}