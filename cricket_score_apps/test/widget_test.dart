import 'package:flutter/material.dart';

void main() {
  runApp(const CricketScorerApp());
}

class CricketScorerApp extends StatelessWidget {
  const CricketScorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pro Scorer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32), // Cricket Green
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const ScorerScreen(),
    );
  }
}

// --- Data Models (Proper OOP Structure) ---

class Batsman {
  String name;
  int runs;
  int ballsFaced;
  int fours;
  int sixes;

  Batsman({
    required this.name,
    this.runs = 0,
    this.ballsFaced = 0,
    this.fours = 0,
    this.sixes = 0,
  });
}

class Bowler {
  String name;
  int runsConceded;
  int wickets;
  int legalBallsDelivered;
  int maidens;

  Bowler({
    required this.name,
    this.runsConceded = 0,
    this.wickets = 0,
    this.legalBallsDelivered = 0,
    this.maidens = 0,
  });

  // Helper to get overs in "X.Y" format
  String get oversDisplay {
    int overs = legalBallsDelivered ~/ 6;
    int balls = legalBallsDelivered % 6;
    return '$overs.$balls';
  }
}

// --- Main Screen ---

class ScorerScreen extends StatefulWidget {
  const ScorerScreen({super.key});

  @override
  State<ScorerScreen> createState() => _ScorerScreenState();
}

class _ScorerScreenState extends State<ScorerScreen> {
  // --- Match State ---
  int totalRuns = 0;
  int totalWickets = 0;
  int matchLegalBalls = 0;
  int extras = 0;
  
  List<String> ballHistory = [];

  // --- Players State ---
  late Batsman striker;
  late Batsman nonStriker;
  late Bowler currentBowler;

  @override
  void initState() {
    super.initState();
    // Initialize dummy players
    striker = Batsman(name: 'Rohit');
    nonStriker = Batsman(name: 'Gill');
    currentBowler = Bowler(name: 'Starc');
  }

  // --- Logic ---

  void _recordBall(int runs, {bool isWide = false, bool isNoBall = false, bool isWicket = false}) {
    setState(() {
      int runsScored = runs;
      
      // 1. Calculate Extras
      int extraRuns = (isWide || isNoBall) ? 1 : 0;
      
      // 2. Update Match Totals
      totalRuns += runsScored + extraRuns;
      if (isWide || isNoBall) extras += 1;

      // 3. Update Overs (Legal balls only)
      if (!isWide && !isNoBall) {
        matchLegalBalls++;
        currentBowler.legalBallsDelivered++;
      }

      // 4. Update Bowler Stats
      currentBowler.runsConceded += runsScored + extraRuns;
      
      if (isWicket) {
        // Exclude runouts from bowler's wickets in a real app, simplified here
        currentBowler.wickets++; 
        totalWickets++;
      }

      // 5. Update Batsman Stats (Striker)
      // Wides don't count as balls faced by batsman
      if (!isWide) { 
        striker.ballsFaced++;
      }
      
      striker.runs += runsScored;
      if (runsScored == 4) striker.fours++;
      if (runsScored == 6) striker.sixes++;

      // 6. Add to history
      String label;
      if (isWicket) {
        label = 'W';
      } else if (isWide) {
        label = 'WD';
      } else if (isNoBall) {
        label = 'NB';
      } else {
        label = '$runs';
      }
      ballHistory.add(label);

      // 7. Logic: Should we swap batsmen?
      // Swap if odd runs scored (1, 3, 5)
      bool shouldSwap = (runsScored % 2 != 0);

      // End of Over Logic (every 6 legal balls)
      if (matchLegalBalls > 0 && matchLegalBalls % 6 == 0 && !isWide && !isNoBall) {
        shouldSwap = !shouldSwap; // Swap logic reverses at end of over
        ballHistory.add('|'); // Visual separator for over
        
        // In a real app, here you would show a popup to select the next bowler
      }

      if (shouldSwap) {
        _swapBatsmen();
      }

      // 8. Handle Wicket (New Batsman)
      if (isWicket) {
        _handleWicket();
      }
    });
  }

  void _swapBatsmen() {
    Batsman temp = striker;
    striker = nonStriker;
    nonStriker = temp;
  }

  void _handleWicket() {
    // Reset striker to a new player
    striker = Batsman(name: 'Batter ${totalWickets + 2}');
  }

  void _undoLastBall() {
    // Simple reset for this demo
    if (matchLegalBalls == 0 && totalRuns == 0) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Undo not implemented in demo')));
  }

  @override
  Widget build(BuildContext context) {
    int completedOversMatch = matchLegalBalls ~/ 6;
    int ballsInOverMatch = matchLegalBalls % 6;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Match Scorer'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: () {
               // Reset Logic could go here
            }, 
            child: const Text('RESET', style: TextStyle(color: Colors.white))
          )
        ],
      ),
      body: Column(
        children: [
          // --- SCOREBOARD HEADER ---
          Container(
            padding: const EdgeInsets.all(20),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Column(
              children: [
                const Text('TEAM A - 1st Innings', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('$totalRuns/$totalWickets', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900)),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Text('($completedOversMatch.$ballsInOverMatch Overs)', style: const TextStyle(fontSize: 20, color: Colors.black54)),
                    ),
                  ],
                ),
                Text('CRR: ${(totalRuns / (matchLegalBalls == 0 ? 1 : matchLegalBalls / 6)).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),

          // --- PLAYERS SECTION ---
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  // Batsmen
                  _buildBatsmanRow(striker, true),
                  const Divider(),
                  _buildBatsmanRow(nonStriker, false),
                  
                  const SizedBox(height: 20),
                  
                  // Bowler Card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                      boxShadow: [
                         BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5, offset: const Offset(0, 2))
                      ]
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(currentBowler.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const Text('Right-arm fast', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                        Row(
                          children: [
                             _buildStatBox('Ov', currentBowler.oversDisplay),
                             const SizedBox(width: 12),
                             _buildStatBox('M', currentBowler.maidens.toString()),
                             const SizedBox(width: 12),
                             _buildStatBox('R', currentBowler.runsConceded.toString()),
                             const SizedBox(width: 12),
                             _buildStatBox('W', currentBowler.wickets.toString()),
                          ],
                        )
                      ],
                    ),
                  ),

                  const Spacer(),
                  // Recent Balls History
                  Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      reverse: true, // Newest balls on the left (or start)
                      itemCount: ballHistory.length,
                      itemBuilder: (context, index) {
                        // Access from end of list to show latest
                        String val = ballHistory[ballHistory.length - 1 - index];
                        if (val == '|') {
                          return Container(width: 2, color: Colors.grey, margin: const EdgeInsets.symmetric(horizontal: 4));
                        }
                        
                        Color bg = Colors.grey[300]!;
                        Color fg = Colors.black;

                        if (val == 'W') { bg = Colors.red; fg = Colors.white; }
                        else if (val == '4' || val == '6') { bg = Colors.green; fg = Colors.white; }
                        else if (val == 'WD' || val == 'NB') { bg = Colors.orange; fg = Colors.black; }

                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: bg,
                            shape: BoxShape.circle,
                          ),
                          child: Text(val, style: TextStyle(color: fg, fontWeight: FontWeight.bold)),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),

          // --- CONTROL PAD ---
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))],
              borderRadius: BorderRadius.vertical(top: Radius.circular(20))
            ),
            child: Column(
              children: [
                // Row 1: 0, 1, 2, 3
                Row(
                  children: [
                    _buildScoreBtn('0', () => _recordBall(0)),
                    _buildScoreBtn('1', () => _recordBall(1)),
                    _buildScoreBtn('2', () => _recordBall(2)),
                    _buildScoreBtn('3', () => _recordBall(3)),
                  ],
                ),
                const SizedBox(height: 12),
                // Row 2: 4, 6, WD, NB
                Row(
                  children: [
                    _buildScoreBtn('4', () => _recordBall(4), color: Colors.green.shade600, textColor: Colors.white),
                    _buildScoreBtn('6', () => _recordBall(6), color: Colors.green.shade800, textColor: Colors.white),
                    _buildScoreBtn('WD', () => _recordBall(1, isWide: true), color: Colors.orange.shade100),
                    _buildScoreBtn('NB', () => _recordBall(1, isNoBall: true), color: Colors.orange.shade100),
                  ],
                ),
                const SizedBox(height: 12),
                // Row 3: OUT, Undo, Swap
                Row(
                  children: [
                    _buildScoreBtn('OUT', () => _recordBall(0, isWicket: true), color: Colors.red, textColor: Colors.white, flex: 2),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 1,
                      child: ElevatedButton(
                        onPressed: _undoLastBall,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          backgroundColor: Colors.grey[700],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                        child: const Icon(Icons.undo),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildBatsmanRow(Batsman player, bool isStriker) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isStriker ? const Color(0xFFE8F5E9) : Colors.transparent, // Light green highlight for striker
        borderRadius: BorderRadius.circular(8),
        border: isStriker ? Border.all(color: Colors.green, width: 1.5) : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.sports_cricket, color: isStriker ? Colors.green : Colors.grey[400]),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        player.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: isStriker ? FontWeight.bold : FontWeight.w500,
                          color: isStriker ? Colors.black : Colors.grey[700]
                        ),
                      ),
                      if (isStriker) const Text(' *', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18)),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${player.runs}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Text(
                '(${player.ballsFaced})',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      ],
    );
  }

  Widget _buildScoreBtn(String label, VoidCallback onPressed, {Color? color, Color? textColor, int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 20),
            backgroundColor: color ?? Colors.white,
            foregroundColor: textColor ?? Colors.black,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: Colors.grey.shade300, width: 1)
            ),
          ),
          child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}