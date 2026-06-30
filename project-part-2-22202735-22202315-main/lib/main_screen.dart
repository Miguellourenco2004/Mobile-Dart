import 'package:flutter/material.dart';
import 'package:prjectcm/screens/screens.dart';



class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[_index].wiget,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          NavigationDestination(icon: Icon(pages[0].icon as IconData?), label: pages[0].title,key: pages[0].key,
          ),
          NavigationDestination(icon: Icon(pages[1].icon as IconData?), label: pages[1].title,key: pages[1].key
          ),
          NavigationDestination(icon: Icon(pages[2].icon as IconData?), label: pages[2].title,key: pages[2].key
          ),
          NavigationDestination(icon: Icon(pages[3].icon as IconData?), label: pages[3].title,key: pages[3].key
          ),
        ],
      ),
    );
  }
}
