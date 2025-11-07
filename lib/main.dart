import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

void main() {
  runApp(const ResponsiveApp());
}

class ResponsiveApp extends StatelessWidget {
  const ResponsiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Responsive Framework Demo',
      debugShowCheckedModeBanner: false,
      builder: (context, widget) => ResponsiveBreakpoints.builder(
        child: widget!,
        breakpoints: [
          const Breakpoint(start: 0, end: 600, name: MOBILE),
          const Breakpoint(start: 601, end: 1024, name: TABLET),
          const Breakpoint(start: 1025, end: double.infinity, name: DESKTOP),
        ],
      ),
      home: const ResponsiveHomePage(),
    );
  }
}

class ResponsiveHomePage extends StatefulWidget {
  const ResponsiveHomePage({super.key});

  @override
  State<ResponsiveHomePage> createState() => _ResponsiveHomePageState();
}

class _ResponsiveHomePageState extends State<ResponsiveHomePage> {
  int _selectedIndex = 0;

  final items = List.generate(20, (i) => 'Item ${i + 1}');

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    final isTablet = ResponsiveBreakpoints.of(context).isTablet;
    final isDesktop = ResponsiveBreakpoints.of(context).isDesktop;

    final orientation = MediaQuery.of(context).orientation;

    int crossAxisCount = 1;
    if (isTablet) {
      crossAxisCount = orientation == Orientation.portrait ? 2 : 3;
    } else if (isDesktop) {
      crossAxisCount = orientation == Orientation.portrait ? 3 : 4;
    }

    if (isDesktop) {
      return Scaffold(
        appBar: AppBar(title: const Text('Responsive Desktop')),
        body: Row(
          children: [
            _buildSideNav(),
            Expanded(child: _buildContent(crossAxisCount)),
          ],
        ),
      );
    } else if (isTablet) {
      return Scaffold(
        appBar: AppBar(title: const Text('Responsive Tablet')),
        body: Row(
          children: [
            _buildNavRail(),
            Expanded(child: _buildContent(crossAxisCount)),
          ],
        ),
      );
    } else {
      return Scaffold(
        appBar: AppBar(title: const Text('Responsive Mobile')),
        body: _buildContent(crossAxisCount),
        bottomNavigationBar: _buildBottomNav(),
      );
    }
  }


  Widget _buildContent(int crossAxisCount) {
    final isGrid = crossAxisCount > 1;

    return OrientationBuilder(
      builder: (context, orientation) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: isGrid
              ? GridView.builder(
                  key: const ValueKey('grid'),
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.2,
                  ),
                  itemBuilder: (context, index) {
                    return _itemCard(items[index]);
                  },
                )
              : ListView.builder(
                  key: const ValueKey('list'),
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) => _itemCard(items[index]),
                ),
        );
      },
    );
  }

  Widget _itemCard(String text) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            text,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: (i) => setState(() => _selectedIndex = i),
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
      ],
    );
  }

  Widget _buildNavRail() {
    return NavigationRail(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (i) => setState(() => _selectedIndex = i),
      labelType: NavigationRailLabelType.selected,
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: Text('Home'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: Text('Profile'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings),
          label: Text('Settings'),
        ),
      ],
    );
  }

  Widget _buildSideNav() {
    return Container(
      width: 240,
      color: Colors.grey.shade100,
      child: ListView(
        children: [
          const DrawerHeader(
            child: Text(
              "Desktop Navigation",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          _navTile(Icons.home, "Home", 0),
          _navTile(Icons.person, "Profile", 1),
          _navTile(Icons.settings, "Settings", 2),
        ],
      ),
    );
  }

  Widget _navTile(IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;
    return ListTile(
      leading: Icon(icon, color: isSelected ? Colors.indigo : null),
      title: Text(label),
      selected: isSelected,
      onTap: () => setState(() => _selectedIndex = index),
    );
  }
}
