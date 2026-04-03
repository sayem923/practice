import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../utils/extensions.dart'; // Import Extensions

class TournamentStatsScreen extends StatefulWidget {
  final Tournament tournament;
  const TournamentStatsScreen({super.key, required this.tournament});

  @override
  State<TournamentStatsScreen> createState() => _TournamentStatsScreenState();
}

class _TournamentStatsScreenState extends State<TournamentStatsScreen> {
  String selectedCategory = "Most Runs";
  final List<String> battingCats = ["Most Runs", "Highest Score", "Best Average", "Best Strike Rate", "Most Hundreds", "Most Fifties", "Most Fours", "Most Sixes"];
  final List<String> bowlingCats = ["Most Wickets", "Best Bowling Average", "Best Bowling", "Most 4 Wickets", "Best Economy", "Best Bowling Strike Rate"];

  @override
  Widget build(BuildContext context) {
    List<PlayerStat> players = widget.tournament.playerStats.values.toList();
    
    // Now this will work because of the extension in extensions.dart
    players.sortByCategory(selectedCategory);

    bool isBattingCat = battingCats.contains(selectedCategory);

    return Row(
      children: [
        // Side Navigation
        Container(width: 130, color: Colors.grey.shade100, child: ListView(children: [
          _buildHeader("Batting"), ...battingCats.map((c) => _buildNavItem(c)),
          _buildHeader("Bowling"), ...bowlingCats.map((c) => _buildNavItem(c)),
        ])),
        
        // Data Table
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView( // Vertical Scroll
              child: DataTable(
                headingRowColor: MaterialStateProperty.all(Colors.grey.shade200),
                columns: [
                  const DataColumn(label: Text("Player")),
                  const DataColumn(label: Text("Mat")),
                  const DataColumn(label: Text("Inn")),
                  DataColumn(label: Text(isBattingCat ? "Runs" : "Wkts")),
                  DataColumn(label: Text(isBattingCat ? "Avg" : "Econ")),
                  DataColumn(label: Text(isBattingCat ? "SR" : "Best")),
                  if (isBattingCat) ...[ const DataColumn(label: Text("4s")), const DataColumn(label: Text("6s")) ]
                ],
                rows: players.take(20).map((p) => DataRow(cells: [
                  DataCell(Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text("${p.matches}")),
                  DataCell(Text("${p.innings}")),
                  DataCell(Text("${isBattingCat ? p.runs : p.wickets}", style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text(isBattingCat ? p.avg.toStringAsFixed(2) : p.econ.toStringAsFixed(2))),
                  DataCell(Text(isBattingCat ? p.sr.toStringAsFixed(1) : p.bestBowling)),
                  if (isBattingCat) ...[ DataCell(Text("${p.fours}")), DataCell(Text("${p.sixes}")) ]
                ])).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(String title) => Padding(padding: const EdgeInsets.fromLTRB(12, 16, 8, 4), child: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade600, fontSize: 13)));
  
  Widget _buildNavItem(String title) {
    bool isSelected = selectedCategory == title;
    return InkWell(
      onTap: () => setState(() => selectedCategory = title),
      child: Container(
        color: isSelected ? const Color(0xFF00695C) : Colors.transparent,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        child: Text(title, style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontSize: 12)),
      ),
    );
  }
}