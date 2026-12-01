import 'package:flutter/material.dart';
import 'schedule_screen.dart';
import 'profile_screen.dart';
import 'admin_screen.dart';
import 'reservation_requests_screen.dart';
import 'home_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class DashboardScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const DashboardScreen({super.key, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 1;
  int _adminTab = 0;

  bool _navHidden = false;
  bool _isDragging = false;
  double _navOffset = 0;
  double _handleDragDistance = 0;

  bool get isAdmin => widget.user['role']?.toString().toUpperCase() == 'ADMIN';

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final barWidth = screenWidth - 48;

    final List<Widget> pages = [
      HomeScreen(user: widget.user),
      ScheduleScreen(user: widget.user), // List of Schedules Page
      if (isAdmin) _buildAdminPage(), // If admin include the Admin Page
      ProfileScreen(user: widget.user), // Profile Page
    ];

    final List<IconData> icons = [
      Icons.home_outlined,
      Icons.calendar_today_outlined,
      if (isAdmin) Icons.admin_panel_settings_outlined,
      Icons.person_outline,
    ];

    final double targetAlignmentX = icons.length > 1
        ? -1.0 + (_selectedIndex / (icons.length - 1)) * 2.0
        : 0.0;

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
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 13, 13, 19),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // SLIDING GOLD PLATE
                      AnimatedAlign(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment(targetAlignmentX, 0.0),
                        child: Container(
                          width: (barWidth - 20) / icons.length,
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFFB48A18),
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                      ),

                      // ICON BUTTONS
                      Row(
                        children: List.generate(
                          icons.length,
                          (index) =>
                              _buildNavItem(icon: icons[index], index: index),
                        ),
                      ),
                    ],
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

  // ADMIN PAGE WITH ROOMS AND REQUESTS PILLS
  Widget _buildAdminPage() {
  return Column(
    children: [
      // HEADER
      Container(
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 13, 13, 19),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'RoomSeek',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.0,
                    color: Colors.white,
                  ),
                ),
                const Icon(
                  Icons.meeting_room_rounded,
                  size: 30,
                  color: Color.fromRGBO(255, 193, 7, 1),
                ),
              ],
            ),
          ),
        ),
      ),

      // SUBHEADER + TAB PILLS
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Admin Dashboard',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                color: const Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 16),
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

      // TAB CONTENT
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

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
        },
        child: SizedBox(
          height: 60,
          child: AnimatedScale(
            scale: isSelected ? 1.15 : 1.0,
            duration: const Duration(milliseconds: 2500),
            curve: Curves.easeOutBack,
            child: Icon(
              icon,
              size: 22,
              color: isSelected
                  ? const Color(0xFFFACC15)
                  : const Color(0xFF9CA3AF),
            ),
          ),
        ),
      ),
    );
  }
}