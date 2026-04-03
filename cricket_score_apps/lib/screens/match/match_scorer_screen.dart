import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../utils/extensions.dart';
import '../../utils/globals.dart'; // ডাটা সেভ করার জন্য

class MatchScorerScreen extends StatefulWidget {
  final String teamA;
  final String teamB;
  final int maxOvers;
  final int playersPerTeam;
  final String strikerName;
  final String nonStrikerName;
  final String bowlerName;
  final String stadium; // নতুন ফিল্ড: স্টেডিয়াম
  
  // Squads
  final List<Player>? initialSquadA;
  final List<Player>? initialSquadB;
   
  final Function(MatchResultData)? onMatchComplete;

  const MatchScorerScreen({
    super.key, 
    required this.teamA, 
    required this.teamB, 
    required this.maxOvers,
    required this.playersPerTeam,
    required this.strikerName,
    required this.nonStrikerName,
    required this.bowlerName,
    required this.stadium,
    this.initialSquadA,
    this.initialSquadB,
    this.onMatchComplete,
  });

  @override
  State<MatchScorerScreen> createState() => _MatchScorerScreenState();
}

class _MatchScorerScreenState extends State<MatchScorerScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  late String currentBattingTeam;
  late String currentBowlingTeam;

  // Match Stats
  int totalRuns = 0;
  int totalWickets = 0;
  int matchBalls = 0; 
  int extras = 0;
  late int totalPlayers;

  // Partnership Stats
  int partRuns = 0;
  int partBalls = 0;

  // Innings Data
  InningsHistory? firstInningsData;
  List<String> ballHistoryDisplay = []; 
  List<BallAction> undoStack = []; 

  // Squads & Players
  List<Player> squadBatting = [];
  List<Player> squadBowling = [];
  List<Batsman> activeBatsmenList = []; 
  List<Bowler> activeBowlersList = []; 
  late Batsman striker;
  late Batsman nonStriker;
  late Bowler currentBowler;
  String? lastBowlerId; 

  bool isMatchOver = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this); // Scorer, Scorecard, Analysis
    currentBattingTeam = widget.teamA;
    currentBowlingTeam = widget.teamB;
    totalPlayers = widget.playersPerTeam;

    // Squad Initialization
    if (widget.initialSquadA != null && widget.initialSquadB != null) {
       squadBatting = List.from(widget.initialSquadA!);
       squadBowling = List.from(widget.initialSquadB!);
    } else {
       _initSquads();
    }

    // Active Players Init
    Player sP = squadBatting.firstWhere((p) => p.name == widget.strikerName, orElse: () => Player(name: widget.strikerName, id: "s_1"));
    Player nsP = squadBatting.firstWhere((p) => p.name == widget.nonStrikerName, orElse: () => Player(name: widget.nonStrikerName, id: "ns_1"));
    Player bP = squadBowling.firstWhere((p) => p.name == widget.bowlerName, orElse: () => Player(name: widget.bowlerName, id: "b_1"));

    striker = Batsman(name: sP.name, id: sP.id);
    nonStriker = Batsman(name: nsP.name, id: nsP.id);
    currentBowler = Bowler(name: bP.name, id: bP.id);

    activeBatsmenList.addAll([striker, nonStriker]);
    activeBowlersList.add(currentBowler);
  }

  void _initSquads() {
    squadBatting = List.generate(totalPlayers, (i) => Player(name: "Player ${i + 1}", id: "bat_$i"));
    squadBowling = List.generate(totalPlayers, (i) => Player(name: "Player ${i + 1}", id: "bowl_$i"));
  }

  // --- FEATURES ---

  // 1. Batsman Swap
  void _swapBatsmen() {
    setState(() {
      Batsman temp = striker;
      striker = nonStriker;
      nonStriker = temp;
    });
  }

  // 2. Settings Dialog
  void _showMatchSettingsDialog() {
    TextEditingController oversCtrl = TextEditingController(text: widget.maxOvers.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Match Settings"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: oversCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Edit Max Overs")),
            const SizedBox(height: 10),
            const Text("Other settings like Target/Team Names can be added here.", style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CLOSE"))
        ],
      ),
    );
  }

  // 3. Player Details
  void _showPlayerDetails(Batsman b) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(b.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF00695C))),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _detailBox("Runs", "${b.runs}"),
                _detailBox("Balls", "${b.balls}"),
                _detailBox("4s", "${b.fours}"),
                _detailBox("6s", "${b.sixes}"),
                _detailBox("SR", b.sr),
              ],
            )
          ],
        ),
      ),
    );
  }
  Widget _detailBox(String label, String val) => Column(children: [Text(label, style: const TextStyle(color: Colors.grey)), Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))]);

  // 4. New Bowler Selection
  Future<void> _showNewBowlerDialog() async {
    await showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Select Next Bowler"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: squadBowling.length,
            itemBuilder: (ctx, i) {
              final p = squadBowling[i];
              if (p.id == currentBowler.id) return const SizedBox.shrink(); // Consecutive overs not allowed
              return ListTile(
                title: Text(p.name),
                onTap: () {
                  setState(() {
                    lastBowlerId = currentBowler.id;
                    var existing = activeBowlersList.where((b) => b.id == p.id);
                    if (existing.isNotEmpty) {
                      currentBowler = existing.first;
                    } else {
                      currentBowler = Bowler(name: p.name, id: p.id);
                      activeBowlersList.add(currentBowler);
                    }
                  });
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  // --- SCORING LOGIC ---

  Future<void> _processDelivery({
    required int runsByBat, required int extraRuns, bool isWide = false, bool isNoBall = false, 
    bool isWicket = false, String? wicketType, String? fielderName, bool isStrikerOut = true, 
  }) async {
    if (isMatchOver) return;

    setState(() {
      int totalDeliveryRuns = runsByBat + extraRuns;
      totalRuns += totalDeliveryRuns;
      if (isWide || isNoBall) extras += extraRuns;

      bool isLegal = !isWide && !isNoBall;
      
      // Partnership
      partRuns += totalDeliveryRuns;
      if (isLegal) {
        matchBalls++;
        currentBowler.balls++;
        partBalls++;
      }

      currentBowler.runs += totalDeliveryRuns;

      if (!isWide) {
        striker.balls++; striker.runs += runsByBat;
        if (runsByBat == 4) striker.fours++;
        if (runsByBat == 6) striker.sixes++;
      }

      // History
      String prefix = isLegal ? "${(matchBalls~/6)}.${matchBalls%6}" : "Ex";
      String label = isWicket ? "W" : (isWide ? "${1+runsByBat}WD" : (isNoBall ? "${1+runsByBat}NB" : "$runsByBat"));
      ballHistoryDisplay.insert(0, "$prefix-$label");
      
      // Undo Stack (Simplified for brevity)
      undoStack.add(BallAction(
        runs: runsByBat, extras: extraRuns, isWide: isWide, isNoBall: isNoBall, isWicket: isWicket, swapped: false, overChanged: false,
        strikerSnapshot: striker.clone(), nonStrikerSnapshot: nonStriker.clone(), bowlerSnapshot: currentBowler.clone(),
        totalRunsSnapshot: totalRuns, totalWicketsSnapshot: totalWickets, matchBallsSnapshot: matchBalls, extrasSnapshot: extras,
        historyItemSnapshot: label, dismissedBatsman: null, lastBowlerIdSnapshot: lastBowlerId
      ));

      // Wicket Logic
      if (isWicket) {
        totalWickets++;
        Batsman victim = isStrikerOut ? striker : nonStriker;
        victim.dismissal = wicketType ?? "out";
        if (isLegal && (wicketType == "Bowled" || wicketType == "Catch" || wicketType == "LBW")) {
          currentBowler.wickets++;
        }
        partRuns = 0; // Reset Partnership
        partBalls = 0;
      }

      // Swap Logic
      bool swap = (runsByBat % 2 != 0);
      bool isOverEnd = (matchBalls > 0 && matchBalls % 6 == 0 && isLegal);

      if (isOverEnd) {
        swap = !swap; // End of over swap
        ballHistoryDisplay.insert(0, "End Over ${matchBalls~/6}");
      }
      if (swap) _swapBatsmen();

      // Save Data
      saveTournaments();
    });

    // Check Dialogs
    if (isWicket && activeBatsmenList.length < totalPlayers) {
      await _showNewBatsmanDialog(isStrikerOut);
    }
    if (matchBalls > 0 && matchBalls % 6 == 0 && !isWide && !isNoBall) {
      await _showNewBowlerDialog();
    }
  }

  Future<void> _showNewBatsmanDialog(bool isStrikerOut) async {
    await showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Select New Batsman"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: squadBatting.length,
            itemBuilder: (ctx, i) {
              final p = squadBatting[i];
              // যদি প্লেয়ার অলরেডি আউট বা খেলছে তবে লিস্টে দেখাবো না
              if (activeBatsmenList.any((b) => b.id == p.id)) return const SizedBox.shrink();
              return ListTile(
                title: Text(p.name),
                onTap: () {
                  setState(() {
                    Batsman newBat = Batsman(name: p.name, id: p.id);
                    activeBatsmenList.add(newBat);
                    if (isStrikerOut) striker = newBat; else nonStriker = newBat;
                  });
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _finishMatch() {
    isMatchOver = true;
    InningsHistory innings2 = InningsHistory(teamName: currentBattingTeam, totalRuns: totalRuns, totalWickets: totalWickets, overs: "${matchBalls~/6}.${matchBalls%6}", batsmen: activeBatsmenList, bowlers: activeBowlersList, squad: squadBatting, extras: extras);
    
    MatchResultData result = MatchResultData(
      winner: totalRuns > 50 ? currentBattingTeam : currentBowlingTeam, // Dummy Winner Logic
      margin: "N/A", stadium: widget.stadium, allBatsmen: activeBatsmenList, allBowlers: activeBowlersList,
      innings2: innings2, teamName1: "First Innings", teamName2: currentBattingTeam, innings1Score: "0/0", innings2Score: "$totalRuns/$totalWickets", fullSquad: []
    );
    if(widget.onMatchComplete != null) widget.onMatchComplete!(result);
    Navigator.pop(context);
  }

  // --- UI BUILDING ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.teamA} vs ${widget.teamB}"),
        backgroundColor: const Color(0xFF00695C),
        actions: [
          IconButton(icon: const Icon(Icons.settings), onPressed: _showMatchSettingsDialog)
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [Tab(text: "SCORER"), Tab(text: "SCORECARD"), Tab(text: "ANALYSIS")],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildScorerTab(),
          _buildScorecardTab(),
          _buildAnalysisTab(),
        ],
      ),
    );
  }

  Widget _buildScorerTab() {
    return SingleChildScrollView( // Responsive Fix
      child: Column(
        children: [
          // 1. Score Header
          Container(
            padding: const EdgeInsets.all(20),
            color: const Color(0xFF00695C),
            width: double.infinity,
            child: Column(
              children: [
                Text("$totalRuns / $totalWickets", style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white)),
                Text("Overs: ${matchBalls~/6}.${matchBalls%6} (${widget.maxOvers})", style: const TextStyle(color: Colors.white70, fontSize: 18)),
                const SizedBox(height: 5),
                Text("Partnership: $partRuns ($partBalls)", style: const TextStyle(color: Colors.yellowAccent, fontWeight: FontWeight.bold)),
                Text("Stadium: ${widget.stadium}", style: const TextStyle(color: Colors.white54, fontSize: 12)),
              ],
            ),
          ),
          
          // 2. Batsmen Area
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            child: Row(
              children: [
                Expanded(child: _buildBatsmanCard(striker, true)),
                IconButton(
                  onPressed: _swapBatsmen, 
                  icon: const Icon(Icons.swap_horiz, size: 30, color: Color(0xFF00695C)),
                  tooltip: "Swap Ends",
                ),
                Expanded(child: _buildBatsmanCard(nonStriker, false)),
              ],
            ),
          ),
          const Divider(),
          
          // 3. Bowler Area
          ListTile(
            leading: const CircleAvatar(backgroundColor: Color(0xFF00695C), child: Icon(Icons.sports_cricket, color: Colors.white)),
            title: Text(currentBowler.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            subtitle: Text("${currentBowler.wickets}-${currentBowler.runs} (${currentBowler.oversDisplay})"),
            trailing: const Text("BOWLING", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          
          // 4. Commentary Widget (Recent Balls)
          Container(
            height: 45,
            margin: const EdgeInsets.symmetric(vertical: 5),
            color: Colors.grey[200],
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: ballHistoryDisplay.length,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemBuilder: (ctx, i) => Center(
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade400)),
                  child: Text(ballHistoryDisplay[i], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),
          
          // 5. Controls
          Wrap(
            spacing: 12, runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              _ctrlBtn("0", () => _processDelivery(runsByBat: 0, extraRuns: 0)),
              _ctrlBtn("1", () => _processDelivery(runsByBat: 1, extraRuns: 0)),
              _ctrlBtn("2", () => _processDelivery(runsByBat: 2, extraRuns: 0)),
              _ctrlBtn("3", () => _processDelivery(runsByBat: 3, extraRuns: 0)),
              _ctrlBtn("4", () => _processDelivery(runsByBat: 4, extraRuns: 0), color: Colors.green),
              _ctrlBtn("6", () => _processDelivery(runsByBat: 6, extraRuns: 0), color: Colors.green),
              _ctrlBtn("WD", () => _handleWide(), color: Colors.orange), // Custom Dialog needed
              _ctrlBtn("NB", () => _handleNoBall(), color: Colors.orange), // Custom Dialog needed
              _ctrlBtn("OUT", () => _handleWicket(), color: Colors.redAccent),
            ],
          ),
          
          const SizedBox(height: 20),
          ElevatedButton(onPressed: _finishMatch, style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), child: const Text("END MATCH")),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildScorecardTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text("Batting", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ...activeBatsmenList.map((b) => ListTile(title: Text(b.name), subtitle: Text(b.dismissal), trailing: Text("${b.runs} (${b.balls})"))),
        const Divider(),
        const Text("Bowling", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ...activeBowlersList.map((b) => ListTile(title: Text(b.name), trailing: Text("${b.wickets}/${b.runs} (${b.oversDisplay})"))),
      ],
    );
  }

  Widget _buildAnalysisTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Run Rate Analysis", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 20),
          Container(
            height: 200, width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(10, (i) => Container(width: 20, height: (i*15)%150 + 20, color: Colors.teal)),
            ),
          ),
          const Center(child: Text("Overs ->", style: TextStyle(color: Colors.grey))),
        ],
      ),
    );
  }

  // --- Helper Widgets & Methods ---

  Widget _buildBatsmanCard(Batsman b, bool onStrike) {
    return InkWell(
      onTap: () => _showPlayerDetails(b),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: onStrike ? const Color(0xFFE0F2F1) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: onStrike ? const Color(0xFF00695C) : Colors.grey.shade300),
        ),
        child: Column(
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(b.name, style: TextStyle(fontWeight: FontWeight.bold, color: onStrike ? const Color(0xFF00695C) : Colors.black)),
              if(onStrike) const Icon(Icons.star, size: 14, color: Colors.orange)
            ]),
            Text("${b.runs} (${b.balls})", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _ctrlBtn(String label, VoidCallback onTap, {Color color = const Color(0xFF455A64)}) {
    return SizedBox(
      width: 65, height: 65,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: EdgeInsets.zero),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ),
    );
  }

  void _handleWide() {
    _processDelivery(runsByBat: 0, extraRuns: 1, isWide: true);
  }
  
  void _handleNoBall() {
    _processDelivery(runsByBat: 0, extraRuns: 1, isNoBall: true);
  }

  void _handleWicket() {
    showDialog(context: context, builder: (context) => AlertDialog(
      title: const Text("Wicket Type"),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(title: const Text("Bowled"), onTap: () { Navigator.pop(context); _processDelivery(runsByBat: 0, extraRuns: 0, isWicket: true, wicketType: "Bowled"); }),
        ListTile(title: const Text("Catch"), onTap: () { Navigator.pop(context); _processDelivery(runsByBat: 0, extraRuns: 0, isWicket: true, wicketType: "Catch"); }),
        ListTile(title: const Text("Run Out"), onTap: () { Navigator.pop(context); _processDelivery(runsByBat: 0, extraRuns: 0, isWicket: true, wicketType: "Run Out"); }),
      ]),
    ));
  }
} 