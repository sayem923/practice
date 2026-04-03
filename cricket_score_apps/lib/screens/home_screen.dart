import 'package:flutter/material.dart';
import 'match/start_match_screen.dart';        // সঠিক পাথ
import 'tournament/tournament_list_screen.dart'; // সঠিক পাথ

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cricket Scorer Pro"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [const Color(0xFF00695C).withOpacity(0.1), Colors.white],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // অ্যাপ লোগো বা আইকন (অপশনাল)
              const Icon(Icons.sports_cricket, size: 80, color: Color(0xFF00695C)),
              const SizedBox(height: 40),

              // কুইক ম্যাচ বাটন
              _buildMenuCard(
                context, 
                "Quick Match", 
                Icons.play_circle_filled, 
                Colors.orange.shade700, 
                () => Navigator.push(context, MaterialPageRoute(builder: (context) => const StartMatchScreen()))
              ),
              
              const SizedBox(height: 20),
              
              // টুর্নামেন্ট মোড বাটন
              _buildMenuCard(
                context, 
                "Tournament Mode", 
                Icons.emoji_events, 
                Colors.teal.shade700, 
                () => Navigator.push(context, MaterialPageRoute(builder: (context) => const TournamentListScreen()))
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 280,
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.85), color],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: Colors.white),
              const SizedBox(width: 20),
              Text(
                title, 
                style: const TextStyle(
                  fontSize: 20, 
                  fontWeight: FontWeight.bold, 
                  color: Colors.white
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}