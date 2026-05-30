import 'package:flutter/material.dart';
import '../../core/theme/space_theme.dart';
import 'home_screen.dart';
import 'apod_screen.dart';
import 'favorites_screen.dart';
import 'launches_screen.dart';
import 'iss_tracker_screen.dart';

class MainNavigationContainer extends StatefulWidget {
  const MainNavigationContainer({Key? key}) : super(key: key);

  @override
  State<MainNavigationContainer> createState() => _MainNavigationContainerState();
}

class _MainNavigationContainerState extends State<MainNavigationContainer> {
  int _currentIndex = 0;

  // 🔥 Adicionei a FavoritesScreen na lista de telas
  final List<Widget> _screens = const [
    HomeScreen(),
    ApodScreen(),
    FavoritesScreen(), // <-- Ela vai ficar na terceira posição
    LaunchesScreen(),
    IssTrackerScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: SpaceTheme.cardBackground,
        selectedItemColor: SpaceTheme.accentBlue,
        unselectedItemColor: SpaceTheme.textSecondary,
        showUnselectedLabels: true,
        // 🔥 Adicionei o ícone correspondente na barra
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Início',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.image_outlined),
            activeIcon: Icon(Icons.image),
            label: 'APOD',
          ),
          // 🔥 Novo item de menu para Favoritos
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            activeIcon: Icon(Icons.calendar_month),
            label: 'Lançamentos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.satellite_alt_outlined),
            activeIcon: Icon(Icons.satellite_alt),
            label: 'ISS',
          ),
        ],
      ),
    );
  }
}