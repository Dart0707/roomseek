import 'package:flutter/material.dart';
import '../services/dashboard_service.dart';
import 'schedule_screen.dart';
import 'profile_screen.dart';
import 'admin_screen.dart';
import 'reservation_requests_screen.dart';

class DashboardScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  final String authToken;

  const DashboardScreen({
    super.key,
    required this.user,
    required this.authToken,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 1;
  int _adminTab = 0;
  late Future<List<Map<String, dynamic>>> _reservationsFuture;

  bool _navHidden = false;
  bool _isDragging = false;
  double _navOffset = 0;
  double _handleDragDistance = 0;

  bool get isAdmin => widget.user['role']?.toString().toUpperCase() == 'ADMIN';

  @override
  void initState() {
    super.initState();
    _reservationsFuture = DashboardService.getUserReservations(
      authToken: widget.authToken,
    );
  }

  void _retryLoadingReservations() {
    setState(() {
      _reservationsFuture = DashboardService.getUserReservations(
        authToken: widget.authToken,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final barWidth = screenWidth - 48;

    final List<Widget> pages = [
      _buildReservationsPage(),
      ScheduleScreen(user: widget.user),

      if (isAdmin) _buildAdminPage(),

      ProfileScreen(user: widget.user),
    ];

    final List<IconData> icons = [
      Icons.home_outlined,
      Icons.calendar_today_outlined,

      if (isAdmin) Icons.admin_panel_settings_outlined,

      Icons.person_outline,
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _selectedIndex, children: pages),

      bottomNavigationBar: SizedBox(
        height: 80,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // MAIN NAVIGATION BAR
            AnimatedPositioned(
              duration: _isDragging
                  ? Duration.zero
                  : const Duration(milliseconds: 300),
              curve: Curves.easeInOutCubic,
              left: _navHidden ? screenWidth : 24 + _navOffset,
              bottom: 20,
              width: barWidth,
              height: 60,
              child: GestureDetector(
                onHorizontalDragStart: (_) {
                  setState(() {
                    _isDragging = true;
                  });
                },
                onHorizontalDragUpdate: (details) {
                  setState(() {
                    _navOffset = (_navOffset + details.delta.dx).clamp(
                      0.0,
                      barWidth,
                    );
                  });
                },
                onHorizontalDragEnd: (details) {
                  final shouldHide =
                      _navOffset > 70 || (details.primaryVelocity ?? 0) > 600;

                  setState(() {
                    _isDragging = false;
                    _navHidden = shouldHide;
                    _navOffset = 0;
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C1C1E),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(
                      icons.length,
                      (index) =>
                          _buildNavItem(icon: icons[index], index: index),
                    ),
                  ),
                ),
              ),
            ),

            // COLLAPSED FLOATING HANDLE
            if (_navHidden)
              Positioned(
                left: 24,
                bottom: 20,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _navHidden = false;
                    });
                  },
                  onHorizontalDragStart: (_) {
                    _handleDragDistance = 0;
                  },
                  onHorizontalDragUpdate: (details) {
                    _handleDragDistance += details.delta.dx;
                  },
                  onHorizontalDragEnd: (_) {
                    if (_handleDragDistance < -20) {
                      setState(() {
                        _navHidden = false;
                      });
                    }
                    _handleDragDistance = 0;
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1E),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.chevron_left,
                      color: Color(0xFFFACC15),
                      size: 30,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildReservationsPage() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Reservations',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _reservationsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Unable to load your reservations.'),
                          TextButton(
                            onPressed: _retryLoadingReservations,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  final reservations = snapshot.data ?? [];
                  if (reservations.isEmpty) {
                    return const Center(
                      child: Text('You have no reservations yet.'),
                    );
                  }

                  return ListView.separated(
                    itemCount: reservations.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final reservation = reservations[index];
                      final roomInfo = reservation['roomInfo'];
                      final roomNumber = roomInfo is Map<String, dynamic>
                          ? roomInfo['roomNumber']?.toString() ??
                                'Room reservation'
                          : 'Room reservation';

                      return Card(
                        child: ListTile(
                          title: Text(roomNumber),
                          subtitle: Text(
                            '${reservation['date']} · '
                            '${reservation['fromTime']} - '
                            '${reservation['toTime']}',
                          ),
                          trailing: Text(
                            reservation['status']?.toString() ?? 'UNKNOWN',
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ADMIN PAGE WITH ROOMS AND REQUESTS PILLS
  Widget _buildAdminPage() {
    return Column(
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Admin Dashboard',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(child: _adminPill('ROOMS', 0)),
                    const SizedBox(width: 24),
                    Expanded(child: _adminPill('REQUESTS', 1)),
                  ],
                ),
              ],
            ),
          ),
        ),

        Expanded(
          child: IndexedStack(
            index: _adminTab,
            children: [
              const AdminScreen(),
              ReservationRequestsScreen(isActive: _adminTab == 1),
            ],
          ),
        ),
      ],
    );
  }

  Widget _adminPill(String label, int index) {
    final isSelected = _adminTab == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _adminTab = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF222222) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF222222)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({required IconData icon, required int index}) {
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: isSelected ? 105 : 54,
        height: 44,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFB48A18) : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Icon(
          icon,
          size: 22,
          color: isSelected ? const Color(0xFFFACC15) : const Color(0xFF9CA3AF),
        ),
      ),
    );
  }
}
