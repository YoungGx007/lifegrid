import 'features/tasks/tasks_screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const LifeGridApp());
}

class LifeGridApp extends StatelessWidget {
  const LifeGridApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LIFEGRID',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0B12),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9565F5),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;

  final navigation = [
    'Overview',
    'Calendar',
    'Tasks',
    'Habits',
    'Reminders',
    'Analytics',
    'Settings',
  ];

  final icons = [
    Icons.dashboard_rounded,
    Icons.calendar_month_rounded,
    Icons.check_circle_outline_rounded,
    Icons.track_changes_rounded,
    Icons.notifications_active_outlined,
    Icons.bar_chart_rounded,
    Icons.settings_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final desktop = width >= 850;

    return Scaffold(
      body: Row(
        children: [
          if (desktop) _buildSidebar(),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(),
              Expanded(
  child: selectedIndex == 0
      ? _buildDashboard()
      : selectedIndex == 2
          ? const TasksScreen()
          : _buildPlaceholder(),
), 
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: desktop
          ? null
          : NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) {
                setState(() => selectedIndex = index);
              },
              destinations: List.generate(
                navigation.length,
                (index) => NavigationDestination(
                  icon: Icon(icons[index]),
                  label: navigation[index],
                ),
              ),
            ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 245,
      color: const Color(0xFF11111B),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 28,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        const Row(
  children: [
    Icon(
      Icons.grid_view_rounded,
      color: Color(0xFFA47BFF),
      size: 32,
    ),
    SizedBox(width: 10),
    Flexible(
      child: Text(
        'LIFEGRID',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    ),
  ],
),
const SizedBox(height: 45), 

          const Text(
            'WORKSPACE',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 11,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 18),
          ...List.generate(navigation.length, (index) {
            final active = selectedIndex == index;

           return Padding(
  padding: const EdgeInsets.only(bottom: 8),
  child: Material(
    color: Colors.transparent,
    borderRadius: BorderRadius.circular(12),
    clipBehavior: Clip.antiAlias,
    child: ListTile( 
                selected: active,
                selectedTileColor: const Color(0xFF28203C),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                leading: Icon(
                  icons[index],
                  color: active
                      ? const Color(0xFFB58BFF)
                      : Colors.grey,
                ),
                title: Text(
                  navigation[index],
                  style: TextStyle(
                    color: active ? Colors.white : Colors.grey,
                    fontWeight:
                        active ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                               onTap: () {
                  setState(() => selectedIndex = index);
                },
              ),
            ),
          ); 
          }),
          const Spacer(),
          const Divider(color: Color(0xFF292936)),
          const ListTile(
            leading: CircleAvatar(
              backgroundColor: Color(0xFF33244F),
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: Text('My Workspace'),
            subtitle: Text('Personal account'),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 75,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFF242430)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              navigation[selectedIndex],
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search),
            tooltip: 'Search',
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
            tooltip: 'Notifications',
          ),
          const SizedBox(width: 8),
          const CircleAvatar(
            radius: 17,
            backgroundColor: Color(0xFF6943A8),
            child: Icon(Icons.person, size: 19),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    final now = DateTime.now();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR PERSONAL COMMAND CENTER',
            style: TextStyle(
              color: Colors.purple.shade200,
              letterSpacing: 2,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Welcome back.',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${_weekday(now.weekday)}, '
            '${now.day} ${_month(now.month)} ${now.year}',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 30),

          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 900
                  ? 4
                  : constraints.maxWidth > 500
                      ? 2
                      : 1;

              final stats = [
                ['TOTAL TASKS', '0', Icons.task_alt],
                ['COMPLETED', '0', Icons.check_circle],
                ['UPCOMING', '0', Icons.event],
                ['PRODUCTIVITY', '0%', Icons.trending_up],
              ];

              return GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: columns == 1 ? 3 : 1.7,
                children: stats.map((stat) {
                  return _statCard(
                    stat[0] as String,
                    stat[1] as String,
                    stat[2] as IconData,
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 30),

          const Text(
            "Today's overview",
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth > 750;

              final schedule = _panel(
                title: 'Upcoming schedule',
                child: const Column(
                  children: [
                    _EmptyState(
                      icon: Icons.calendar_today_outlined,
                      message: 'Your day is open.',
                      description:
                          'Your scheduled events will appear here.',
                    ),
                  ],
                ),
              );

              final tasks = _panel(
                title: 'My tasks',
                child: const _EmptyState(
                  icon: Icons.checklist_rounded,
                  message: 'No tasks yet.',
                  description: 'Your next steps will appear here.',
                ),
              );

              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: schedule),
                    const SizedBox(width: 16),
                    Expanded(child: tasks),
                  ],
                );
              }

              return Column(
                children: [
                  schedule,
                  const SizedBox(height: 16),
                  tasks,
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF151520),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF292637)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: const Color(0xFFAD86FF), size: 25),
          Text(
            value,
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 11,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _panel({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF151520),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF292637)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Text(
        '${navigation[selectedIndex]} module coming next.',
        style: const TextStyle(fontSize: 20),
      ),
    );
  }

  String _weekday(int day) {
    return [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday',
      'Friday', 'Saturday', 'Sunday'
    ][day - 1];
  }

  String _month(int month) {
    return [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ][month - 1];
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String description;

  const _EmptyState({
    required this.icon,
    required this.message,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Icon(icon, size: 36, color: Colors.purple.shade200),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
