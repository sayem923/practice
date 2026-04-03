import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../utils/globals.dart';
import 'tournament_dashboard.dart';

class TournamentListScreen extends StatefulWidget {
  const TournamentListScreen({super.key});

  @override
  State<TournamentListScreen> createState() => _TournamentListScreenState();
}

class _TournamentListScreenState extends State<TournamentListScreen> {
  void _showCreateTournamentDialog() {
    TextEditingController nameCtrl = TextEditingController();
    int numberOfTeams = 2;
    // Simple implementation for team names
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Create Tournament"),
          content: Column(
             mainAxisSize: MainAxisSize.min,
             children: [
               TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Tournament Name")),
               const SizedBox(height: 10),
               DropdownButtonFormField<int>(
                 value: numberOfTeams,
                 items: [2, 4, 6, 8].map((e) => DropdownMenuItem(value: e, child: Text("$e Teams"))).toList(),
                 onChanged: (v) => setState(() => numberOfTeams = v!),
                 decoration: const InputDecoration(labelText: "Teams Count"),
               )
             ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
            ElevatedButton(
              onPressed: () {
                // Create dummy teams for now
                List<String> teams = List.generate(numberOfTeams, (i) => "Team ${i+1}");
                Map<String, TeamStats> tStats = { for (var t in teams) t : TeamStats(teamName: t) };
                
                setState(() {
                  globalTournaments.add(Tournament(
                    name: nameCtrl.text.isEmpty ? "New Tournament" : nameCtrl.text,
                    teams: teams,
                    matches: [],
                    teamStats: tStats,
                    playerStats: {},
                  ));
                });
                Navigator.pop(context);
              },
              child: const Text("CREATE"),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tournaments"), backgroundColor: const Color(0xFF00695C), foregroundColor: Colors.white),
      body: globalTournaments.isEmpty 
        ? Center(child: Text("No tournaments yet. Create one!", style: TextStyle(color: Colors.grey[600])))
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: globalTournaments.length,
            itemBuilder: (context, index) => _buildTournamentItem(context, globalTournaments[index]),
          ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateTournamentDialog, icon: const Icon(Icons.add), label: const Text("Create"), backgroundColor: const Color(0xFF00695C), foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildTournamentItem(BuildContext context, Tournament tournament) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const CircleAvatar(backgroundColor: Color(0xFFE0F2F1), child: Icon(Icons.emoji_events, color: Color(0xFF00695C))),
        title: Text(tournament.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("${tournament.teams.length} Teams • ${tournament.matches.length} Matches"),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => TournamentDashboard(tournament: tournament))),
      ),
    );
  }
}