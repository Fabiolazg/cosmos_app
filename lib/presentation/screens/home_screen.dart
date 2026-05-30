import 'package:flutter/material.dart';
import '../../core/theme/space_theme.dart';
import '../widgets/explore_card.dart';
import '../widgets/stat_card.dart';
import 'apod_screen.dart';
import 'launches_screen.dart';
import 'iss_tracker_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bem-vindo de volta', style: TextStyle(fontSize: 14, color: SpaceTheme.textSecondary, fontWeight: FontWeight.normal)),
            Text('Explorador do Espaço', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: SpaceTheme.textPrimary)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.rocket_launch, color: SpaceTheme.accentBlue),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner de Destaque
            Container(
              width: double.infinity,
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: const DecorationImage(
                  image: NetworkImage('https://images.unsplash.com/photo-1614728894747-a83421e2b9c9?q=80&w=1000'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('✨ Destaque', style: TextStyle(color: SpaceTheme.accentBlue, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Explore o Universo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    Text('Imagens diárias do cosmos e dados ao vivo', style: TextStyle(color: SpaceTheme.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Seção Explorar
            const Text('Explorar', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: SpaceTheme.textPrimary)),
            const SizedBox(height: 8),

            // 🔥 Clicar aqui agora abre a tela APOD diretamente por cima!
            ExploreCard(
              icon: Icons.image_outlined,
              title: 'Imagem do Dia',
              subtitle: 'Maravilhas cósmicas diárias da NASA',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ApodScreen()),
                );
              },
            ),

            // 🔥 Clicar aqui abre a tela de Lançamentos
            ExploreCard(
              icon: Icons.calendar_month_outlined,
              title: 'Próximos Lançamentos',
              subtitle: 'Acompanhe lançamentos de foguetes',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LaunchesScreen()),
                );
              },
            ),

            // 🔥 Clicar aqui abre a tela do Satélite ISS
            ExploreCard(
              icon: Icons.satellite_alt_outlined,
              title: 'Rastreador ISS',
              subtitle: 'Localização da estação em tempo real',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const IssTrackerScreen()),
                );
              },
            ),
            const SizedBox(height: 24),

            // Seção Estatísticas Rápidas
            const Text('Estatísticas Rápidas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: SpaceTheme.textPrimary)),
            const SizedBox(height: 12),
            const Row(
              children: [
                StatCard(value: '10K+', label: 'Imagens'),
                SizedBox(width: 12),
                StatCard(value: '500+', label: 'Lançamentos'),
                SizedBox(width: 12),
                StatCard(value: '24/7', label: 'Rastreamento'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}