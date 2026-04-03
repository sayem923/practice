import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../utils/extensions.dart'; // Import Extensions
import '../match/match_detail_screen.dart';
import '../match/start_match_screen.dart';
import 'tournament_stats_screen.dart';

class TournamentDashboard extends StatefulWidget {
  final Tournament tournament;
  const TournamentDashboard({super.key, required this.tournament});

  @override
  State<TournamentDashboard> createState() => _TournamentDashboardState();
}

class _TournamentDashboardState extends State<TournamentDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  void _scheduleMatchDialog() {
    String? teamA;
    String? teamB;
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setStateDialog) {
        return AlertDialog(
          title: const Text("Schedule Match"),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: "Team A"), value: teamA, items: widget.tournament.teams.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(), onChanged: (v) => setStateDialog(() => teamA = v)),
            DropdownButtonFormField<String>(decoration: const InputDecoration(labelText: "Team B"), value: teamB, items: widget.tournament.teams.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(), onChanged: (v) => setStateDialog(() => teamB = v)),
            // Date Picker Placeholder
          ]),
          actions: [
            TextButton(onPressed: () {
               if(teamA != null && teamB != null) {
                 setState(() {
                   widget.tournament.matches.add(TournamentMatch(id: DateTime.now().toString(), teamA: teamA!, teamB: teamB!, date: selectedDate.toString(), time: selectedTime.toString()));
                 });
                 Navigator.pop(context);
               }
            }, child: const Text("SCHEDULE"))
          ],
        );
      }),
    );
  }

  void _onMatchCompleted(TournamentMatch match, MatchResultData result) {
    setState(() {
      match.isCompleted = true;
      match.matchData = result;

      // Update Points Table
      var statsA = widget.tournament.teamStats[match.teamA]!;
      var statsB = widget.tournament.teamStats[match.teamB]!;
      statsA.played++; statsB.played++;
      
      if (result.winner == match.teamA) {
        statsA.won++; statsB.lost++; statsA.points += 2;
      } else {
        statsB.won++; statsA.lost++; statsB.points += 2;
      }

      // Update Player Stats (Simplified Loop)
      for (var b in result.allBatsmen) {
         _updateBattingStats(b);
      }
      for (var b in result.allBowlers) {
         _updateBowlingStats(b);
      }
    });
  }

  void _updateBattingStats(Batsman b) {
    var p = widget.tournament.playerStats.putIfAbsent(b.name, () => PlayerStat(name: b.name));
    p.matches++; p.innings++; p.runs += b.runs; p.balls += b.balls; 
    p.fours += b.fours; p.sixes += b.sixes;
    if (b.dismissal == "not out") p.notOuts++;
    if (b.runs >= 100) p.hundreds++;
    else if (b.runs >= 50) p.fifties++;
    if (b.runs > p.highestScore) p.highestScore = b.runs;
  }

  void _updateBowlingStats(Bowler b) {
     var p = widget.tournament.playerStats.putIfAbsent(b.name, () => PlayerStat(name: b.name));
     if(p.matches == 0) p.matches++; // Rough estimate if not in batting
     p.wickets += b.wickets; p.runsConceded += b.runs; 
     p.oversBowled += (b.balls / 6) + (b.balls % 6) / 6.0;
     if(b.wickets >= 4) p.fourWickets++;
     if(b.wickets > p.bbWickets || (b.wickets == p.bbWickets && b.runs < p.bbRuns)) {
       p.bbWickets = b.wickets; p.bbRuns = b.runs;
     }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tournament.name), 
        bottom: TabBar(controller: _tabController, tabs: const [Tab(text: "MATCHES"), Tab(text: "TABLE"), Tab(text: "STATS")], labelColor: Colors.white, unselectedLabelColor: Colors.white70),
        backgroundColor: const Color(0xFF00695C),
        foregroundColor: Colors.white,
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMatchesList(),
          _buildPointsTable(),
          TournamentStatsScreen(tournament: widget.tournament), // Pass tournament
        ],
      ),
      floatingActionButton: FloatingActionButton(onPressed: _scheduleMatchDialog, child: const Icon(Icons.add), backgroundColor: const Color(0xFF00695C), foregroundColor: Colors.white),
    );
  }

  Widget _buildMatchesList() {
    return ListView.builder(
      itemCount: widget.tournament.matches.length,
      itemBuilder: (context, index) {
        final match = widget.tournament.matches[index];
        return Card(
          margin: const EdgeInsets.all(8),
          child: ListTile(
            title: Text("${match.teamA} vs ${match.teamB}"),
            subtitle: Text(match.isCompleted ? "Winner: ${match.matchData?.winner}" : "Scheduled"),
            trailing: match.isCompleted ? const Icon(Icons.check_circle, color: Colors.green) : const Icon(Icons.schedule, color: Colors.orange),
            onTap: () {
               if (match.isCompleted) {
                 Navigator.push(context, MaterialPageRoute(builder: (context) => MatchDetailScreen(match: match)));
               } else {
                 _showStartMatchOptions(match);
               }
            },
          ),
        );
      },
    );
  }

  void _showStartMatchOptions(TournamentMatch match) {
    showModalBottomSheet(context: context, builder: (context) => Container(
      padding: const EdgeInsets.all(16),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text("Match Options", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ListTile(
          leading: const Icon(Icons.sports_cricket),
          title: const Text("Start Scoring"),
          onTap: () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (context) => StartMatchScreen(
              initialTeamA: match.teamA, initialTeamB: match.teamB,
              onMatchComplete: (result) => _onMatchCompleted(match, result),
            )));
          },
        )
      ]),
    ));
  }

  Widget _buildPointsTable() {
    var statsList = widget.tournament.teamStats.values.toList();
    statsList.sort((a, b) => b.points.compareTo(a.points));
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [DataColumn(label: Text("Team")), DataColumn(label: Text("P")), DataColumn(label: Text("W")), DataColumn(label: Text("L")), DataColumn(label: Text("Pts"))],
        rows: statsList.map((stat) => DataRow(cells: [
          DataCell(Text(stat.teamName, style: const TextStyle(fontWeight: FontWeight.bold))),
          DataCell(Text("${stat.played}")),
          DataCell(Text("${stat.won}")),
          DataCell(Text("${stat.lost}")),
          DataCell(Text("${stat.points}", style: const TextStyle(fontWeight: FontWeight.bold))),
        ])).toList(),
      ),
    );
  }
}