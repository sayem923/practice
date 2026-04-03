import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../utils/extensions.dart'; // Import extensions

class MatchDetailScreen extends StatelessWidget {
  final TournamentMatch match;
  const MatchDetailScreen({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    final data = match.matchData;
    if (data == null) return Scaffold(appBar: AppBar(title: const Text("Match Details")), body: const Center(child: Text("Match not started")));

    return Scaffold(
      appBar: AppBar(title: Text("${match.teamA} vs ${match.teamB}"), backgroundColor: const Color(0xFF00695C), foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Text("Stadium: ${data.stadium}", style: const TextStyle(color: Colors.grey))),
            Center(child: Text(data.margin, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green))),
            const SizedBox(height: 20),
            
            // Scorecards
            if (data.innings1 != null) _buildInningsScorecard(data.innings1!),
            if (data.innings2 != null) _buildInningsScorecard(data.innings2!),

            // Graphs
            const SizedBox(height: 20),
            const Text("Run Analysis (Team Comparison)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            _buildTeamComparisonGraph(data),

            const SizedBox(height: 20),
            const Text("Runs Per Over (2nd Innings)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            _buildOverGraph(data.innings2),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamComparisonGraph(MatchResultData data) {
    int s1 = int.tryParse(data.innings1Score.split('/')[0]) ?? 0;
    int s2 = int.tryParse(data.innings2Score.split('/')[0]) ?? 0;
    int max = s1 > s2 ? s1 : s2;
    if (max == 0) max = 1;

    return Column(
      children: [
        _buildBar(data.teamName1, s1, max, Colors.blue),
        const SizedBox(height: 8),
        _buildBar(data.teamName2, s2, max, Colors.orange),
      ],
    );
  }

  Widget _buildBar(String label, int val, int max, Color color) {
    return Row(
      children: [
        SizedBox(width: 80, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
        Expanded(
          child: Stack(
            children: [
              Container(height: 20, color: Colors.grey[200]),
              FractionallySizedBox(widthFactor: val / max, child: Container(height: 20, color: color)),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text("$val"),
      ],
    );
  }

  Widget _buildOverGraph(InningsHistory? innings) {
    if (innings == null) return const Text("No Data");
    return Container(
      height: 150,
      padding: const EdgeInsets.all(10),
      color: Colors.grey[100],
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(10, (index) { 
          double height = (index * 10) % 80 + 10;
          return Container(width: 15, height: height, color: Colors.teal);
        }),
      ),
    );
  }

  Widget _buildInningsScorecard(InningsHistory innings) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        title: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(innings.teamName, style: const TextStyle(fontWeight: FontWeight.bold)), Text("${innings.totalRuns}/${innings.totalWickets} (${innings.overs})")]),
        children: [
           ...innings.batsmen.map((b) => ListTile(title: Text(b.name), subtitle: Text(b.dismissal), trailing: Text("${b.runs}(${b.balls})", style: const TextStyle(fontWeight: FontWeight.bold)))),
        ],
      ),
    );
  }
}