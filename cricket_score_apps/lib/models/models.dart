import 'dart:convert';

class Player {
  String name;
  String id;
  Player({required this.name, required this.id});

  Map<String, dynamic> toJson() => {'name': name, 'id': id};
  factory Player.fromJson(Map<String, dynamic> json) => Player(name: json['name'], id: json['id']);
}

class Batsman {
  String name;
  String id;
  int runs;
  int balls;
  int fours;
  int sixes;
  String dismissal;

  Batsman({required this.name, required this.id, this.runs = 0, this.balls = 0, this.fours = 0, this.sixes = 0, this.dismissal = "not out"});
  
  Batsman clone() => Batsman(name: name, id: id, runs: runs, balls: balls, fours: fours, sixes: sixes, dismissal: dismissal);

  Map<String, dynamic> toJson() => {
    'name': name, 'id': id, 'runs': runs, 'balls': balls, 'fours': fours, 'sixes': sixes, 'dismissal': dismissal
  };
  factory Batsman.fromJson(Map<String, dynamic> json) => Batsman(
    name: json['name'], id: json['id'], runs: json['runs'], balls: json['balls'], fours: json['fours'], sixes: json['sixes'], dismissal: json['dismissal']
  );
}

class Bowler {
  String name;
  String id;
  int runs;
  int wickets;
  int balls;
  int maidens;

  Bowler({required this.name, required this.id, this.runs = 0, this.wickets = 0, this.balls = 0, this.maidens = 0});
  
  Bowler clone() => Bowler(name: name, id: id, runs: runs, wickets: wickets, balls: balls, maidens: maidens);

  Map<String, dynamic> toJson() => {
    'name': name, 'id': id, 'runs': runs, 'wickets': wickets, 'balls': balls, 'maidens': maidens
  };
  factory Bowler.fromJson(Map<String, dynamic> json) => Bowler(
    name: json['name'], id: json['id'], runs: json['runs'], wickets: json['wickets'], balls: json['balls'], maidens: json['maidens']
  );
}

class PlayerStat {
  String name;
  int matches = 0;
  int innings = 0;
  int notOuts = 0;
  int runs = 0;
  int balls = 0;
  int fours = 0;
  int sixes = 0;
  int hundreds = 0;
  int fifties = 0;
  int nineties = 0;
  int highestScore = 0;
  int wickets = 0;
  int runsConceded = 0;
  double oversBowled = 0.0;
  int fourWickets = 0;
  int bbWickets = 0;
  int bbRuns = 0;

  PlayerStat({required this.name});

  Map<String, dynamic> toJson() => {
    'name': name, 'matches': matches, 'innings': innings, 'notOuts': notOuts, 'runs': runs,
    'balls': balls, 'fours': fours, 'sixes': sixes, 'hundreds': hundreds, 'fifties': fifties,
    'nineties': nineties, 'highestScore': highestScore, 'wickets': wickets, 'runsConceded': runsConceded,
    'oversBowled': oversBowled, 'fourWickets': fourWickets, 'bbWickets': bbWickets, 'bbRuns': bbRuns
  };
  
  factory PlayerStat.fromJson(Map<String, dynamic> json) {
    var stat = PlayerStat(name: json['name']);
    stat.matches = json['matches']; stat.innings = json['innings']; stat.notOuts = json['notOuts'];
    stat.runs = json['runs']; stat.balls = json['balls']; stat.fours = json['fours']; stat.sixes = json['sixes'];
    stat.hundreds = json['hundreds']; stat.fifties = json['fifties']; stat.nineties = json['nineties'];
    stat.highestScore = json['highestScore']; stat.wickets = json['wickets']; stat.runsConceded = json['runsConceded'];
    stat.oversBowled = (json['oversBowled'] as num).toDouble(); stat.fourWickets = json['fourWickets'];
    stat.bbWickets = json['bbWickets']; stat.bbRuns = json['bbRuns'];
    return stat;
  }
}

class TeamStats {
  String teamName;
  int played = 0;
  int won = 0;
  int lost = 0;
  int points = 0;
  TeamStats({required this.teamName, this.played = 0, this.won = 0, this.lost = 0, this.points = 0});

  Map<String, dynamic> toJson() => {'teamName': teamName, 'played': played, 'won': won, 'lost': lost, 'points': points};
  factory TeamStats.fromJson(Map<String, dynamic> json) => TeamStats(
    teamName: json['teamName'], played: json['played'], won: json['won'], lost: json['lost'], points: json['points']
  );
}

class InningsHistory {
  final String teamName;
  final int totalRuns;
  final int totalWickets;
  final String overs;
  final List<Batsman> batsmen;
  final List<Bowler> bowlers;
  final List<Player> squad;
  final int extras;

  InningsHistory({required this.teamName, required this.totalRuns, required this.totalWickets, required this.overs, required this.batsmen, required this.bowlers, required this.squad, required this.extras});

  Map<String, dynamic> toJson() => {
    'teamName': teamName, 'totalRuns': totalRuns, 'totalWickets': totalWickets, 'overs': overs, 'extras': extras,
    'batsmen': batsmen.map((e) => e.toJson()).toList(),
    'bowlers': bowlers.map((e) => e.toJson()).toList(),
    'squad': squad.map((e) => e.toJson()).toList(),
  };
  factory InningsHistory.fromJson(Map<String, dynamic> json) => InningsHistory(
    teamName: json['teamName'], totalRuns: json['totalRuns'], totalWickets: json['totalWickets'],
    overs: json['overs'], extras: json['extras'],
    batsmen: (json['batsmen'] as List).map((e) => Batsman.fromJson(e)).toList(),
    bowlers: (json['bowlers'] as List).map((e) => Bowler.fromJson(e)).toList(),
    squad: (json['squad'] as List).map((e) => Player.fromJson(e)).toList(),
  );
}

class MatchResultData {
  final String winner;
  final String margin;
  final String stadium;
  final List<Batsman> allBatsmen;
  final List<Bowler> allBowlers;
  final InningsHistory? innings1;
  final InningsHistory? innings2;
  final String teamName1;
  final String teamName2;
  final String innings1Score;
  final String innings2Score;
  final List<Player> fullSquad;

  MatchResultData({required this.winner, required this.margin, this.stadium = "Unknown", required this.allBatsmen, required this.allBowlers, this.innings1, this.innings2, required this.teamName1, required this.teamName2, required this.innings1Score, required this.innings2Score, required this.fullSquad});

  Map<String, dynamic> toJson() => {
    'winner': winner, 'margin': margin, 'stadium': stadium,
    'allBatsmen': allBatsmen.map((e) => e.toJson()).toList(),
    'allBowlers': allBowlers.map((e) => e.toJson()).toList(),
    'innings1': innings1?.toJson(), 'innings2': innings2?.toJson(),
    'teamName1': teamName1, 'teamName2': teamName2,
    'innings1Score': innings1Score, 'innings2Score': innings2Score,
    'fullSquad': fullSquad.map((e) => e.toJson()).toList(),
  };

  factory MatchResultData.fromJson(Map<String, dynamic> json) => MatchResultData(
    winner: json['winner'], margin: json['margin'], stadium: json['stadium'] ?? "Unknown",
    allBatsmen: (json['allBatsmen'] as List).map((e) => Batsman.fromJson(e)).toList(),
    allBowlers: (json['allBowlers'] as List).map((e) => Bowler.fromJson(e)).toList(),
    innings1: json['innings1'] != null ? InningsHistory.fromJson(json['innings1']) : null,
    innings2: json['innings2'] != null ? InningsHistory.fromJson(json['innings2']) : null,
    teamName1: json['teamName1'], teamName2: json['teamName2'],
    innings1Score: json['innings1Score'], innings2Score: json['innings2Score'],
    fullSquad: (json['fullSquad'] as List).map((e) => Player.fromJson(e)).toList(),
  );
}

class TournamentMatch {
  String id;
  String teamA;
  String teamB;
  String date;
  String time;
  bool isCompleted;
  MatchResultData? matchData;

  TournamentMatch({required this.id, required this.teamA, required this.teamB, required this.date, required this.time, this.isCompleted = false, this.matchData});

  Map<String, dynamic> toJson() => {
    'id': id, 'teamA': teamA, 'teamB': teamB, 'date': date, 'time': time,
    'isCompleted': isCompleted, 'matchData': matchData?.toJson()
  };
  factory TournamentMatch.fromJson(Map<String, dynamic> json) => TournamentMatch(
    id: json['id'], teamA: json['teamA'], teamB: json['teamB'], date: json['date'], time: json['time'],
    isCompleted: json['isCompleted'],
    matchData: json['matchData'] != null ? MatchResultData.fromJson(json['matchData']) : null
  );
}

class Tournament {
  String name;
  List<String> teams;
  List<TournamentMatch> matches;
  Map<String, TeamStats> teamStats;
  Map<String, PlayerStat> playerStats;

  Tournament({required this.name, required this.teams, required this.matches, required this.teamStats, required this.playerStats});

  Map<String, dynamic> toJson() => {
    'name': name,
    'teams': teams,
    'matches': matches.map((e) => e.toJson()).toList(),
    'teamStats': teamStats.map((k, v) => MapEntry(k, v.toJson())),
    'playerStats': playerStats.map((k, v) => MapEntry(k, v.toJson())),
  };

  factory Tournament.fromJson(Map<String, dynamic> json) => Tournament(
    name: json['name'],
    teams: List<String>.from(json['teams']),
    matches: (json['matches'] as List).map((e) => TournamentMatch.fromJson(e)).toList(),
    teamStats: (json['teamStats'] as Map<String, dynamic>).map((k, v) => MapEntry(k, TeamStats.fromJson(v))),
    playerStats: (json['playerStats'] as Map<String, dynamic>).map((k, v) => MapEntry(k, PlayerStat.fromJson(v))),
  );
}

class BallAction {
   final int runs; final int extras; final bool isWide; final bool isNoBall; final bool isWicket; final bool swapped; final bool overChanged;
   final Batsman strikerSnapshot; final Batsman nonStrikerSnapshot; final Bowler bowlerSnapshot;
   final int totalRunsSnapshot; final int totalWicketsSnapshot; final int matchBallsSnapshot; final int extrasSnapshot;
   final String historyItemSnapshot; final String? lastBowlerIdSnapshot; final Batsman? dismissedBatsman;

   BallAction({required this.runs, required this.extras, required this.isWide, required this.isNoBall, required this.isWicket, required this.swapped, required this.overChanged, required this.strikerSnapshot, required this.nonStrikerSnapshot, required this.bowlerSnapshot, required this.totalRunsSnapshot, required this.totalWicketsSnapshot, required this.matchBallsSnapshot, required this.extrasSnapshot, required this.historyItemSnapshot, this.lastBowlerIdSnapshot, this.dismissedBatsman});
}