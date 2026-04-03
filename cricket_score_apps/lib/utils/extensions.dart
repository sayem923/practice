import '../models/models.dart';

extension PlayerStatMetrics on PlayerStat {
  double get avg {
    int timesDismissed = innings - notOuts;
    if (timesDismissed == 0) return runs.toDouble();
    return runs / timesDismissed;
  }

  double get sr => balls > 0 ? (runs / balls) * 100 : 0.0;
  double get econ => oversBowled > 0 ? runsConceded / oversBowled : 0.0;
  double get bowlSr => wickets > 0 ? (oversBowled * 6) / wickets : 0.0;
  double get bowlAvg => wickets > 0 ? runsConceded / wickets : 0.0;
  String get bestBowling => "$bbWickets/$bbRuns";
}

extension BatsmanLogic on Batsman {
  String get sr {
    if (balls == 0) return "0.0";
    return ((runs / balls) * 100).toStringAsFixed(1);
  }

  Batsman clone() {
    return Batsman(
      name: name, id: id, runs: runs, balls: balls, fours: fours, sixes: sixes, dismissal: dismissal,
    );
  }
}

extension BowlerLogic on Bowler {
  String get oversDisplay => '${balls ~/ 6}.${balls % 6}';

  Bowler clone() {
    return Bowler(
      name: name, id: id, runs: runs, wickets: wickets, balls: balls, maidens: maidens,
    );
  }
}

// এই এক্সটেনশনটি মিসিং ছিল, যা টুর্নামেন্ট স্ট্যাটস সর্টিংয়ের জন্য দরকার
extension PlayerStatListLogic on List<PlayerStat> {
  void sortByCategory(String category) {
    switch (category) {
      case "Most Runs": sort((a, b) => b.runs.compareTo(a.runs)); break;
      case "Highest Score": sort((a, b) => b.highestScore.compareTo(a.highestScore)); break;
      case "Best Average": sort((a, b) => b.avg.compareTo(a.avg)); break;
      case "Best Strike Rate": sort((a, b) => b.sr.compareTo(a.sr)); break;
      case "Most Hundreds": sort((a, b) => b.hundreds.compareTo(a.hundreds)); break;
      case "Most Fifties": sort((a, b) => b.fifties.compareTo(a.fifties)); break;
      case "Most Fours": sort((a, b) => b.fours.compareTo(a.fours)); break;
      case "Most Sixes": sort((a, b) => b.sixes.compareTo(a.sixes)); break;
      case "Most Nineties": sort((a, b) => b.nineties.compareTo(a.nineties)); break;
      
      case "Most Wickets": sort((a, b) => b.wickets.compareTo(a.wickets)); break;
      case "Best Bowling Average": sort((a, b) { 
        if(a.wickets==0) return 1; if(b.wickets==0) return -1; 
        return a.bowlAvg.compareTo(b.bowlAvg); 
      }); break;
      case "Best Bowling": sort((a, b) { 
        if (b.bbWickets != a.bbWickets) return b.bbWickets.compareTo(a.bbWickets); 
        return a.bbRuns.compareTo(b.bbRuns); 
      }); break;
      case "Most 4 Wickets": sort((a, b) => b.fourWickets.compareTo(a.fourWickets)); break;
      case "Best Economy": sort((a, b) {
        if (a.oversBowled == 0) return 1; if (b.oversBowled == 0) return -1;
        return a.econ.compareTo(b.econ);
      }); break;
      case "Best Bowling Strike Rate": sort((a, b) {
        if (a.wickets == 0) return 1; if (b.wickets == 0) return -1;
        return a.bowlSr.compareTo(b.bowlSr);
      }); break;
    }
  }
}