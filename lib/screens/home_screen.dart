import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import '../services/reservation_service.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<BoxShadow> _shadows = [
    const BoxShadow(
      blurRadius: 8,
      color: Color.fromARGB(255, 200, 200, 200),
      spreadRadius: 0,
    ),
  ];
  final Color _yellow = const Color(0xFFFFC107);

  List<dynamic> _rooms = [];
  String _username = "";

  @override
  void initState() {
    super.initState();
    _username = widget.user['name'].toString();
    _fetchRooms();
  }

  Future<void> _fetchRooms() async {
    final fetched = await ReservationService.getUserReservations(
      idNum: widget.user['idNum'].toString(),
    );

    if (mounted) {
      setState(() {
        _rooms = List<dynamic>.from(fetched);
      });
    }
  }

  Widget _status(String status) {
    Color bg, fg;
    switch (status) {
      case "APPROVED":
        bg = const Color(0xFFE6F8EB);
        fg = const Color(0xFF2A884A);
        break;
      case "PENDING":
        bg = const Color(0xFFF8F7E6);
        fg = const Color(0xFFFFC107);
        break;
      case "REJECTED":
        bg = const Color(0xFFFFE3E3);
        fg = const Color(0xFFE20000);
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 2),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        color: bg,
      ),
      child: Text(
        status,
        style: GoogleFonts.plusJakartaSans(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _createRoom(dynamic room) {
    return GestureDetector(
      onTap: () => _showRoom(room),
      child: Container(
        padding: const EdgeInsets.all(15),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: _shadows,
        ),
        child: Row(
          children: [
            // room number
            Container(
              margin: const EdgeInsets.only(right: 12),
              height: 80,
              width: 80,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7E1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                room['roomInfo']['roomNumber'].toString(),
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 26,
                ),
              ),
            ),

            // details
            Expanded(
              flex: 7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _status(room['status'].toString()),
                  const SizedBox(height: 10),

                  // DATE - top row
                  Text(
                    "DATE",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: const Color.fromARGB(255, 175, 175, 175),
                    ),
                  ),
                  const SizedBox(height: 4),

                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 12,
                        color: _yellow,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat(
                          "MMMM d, yyyy",
                        ).format(DateTime.parse(room['date'])),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // START and END - bottom row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "START",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: const Color.fromARGB(255, 175, 175, 175),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.schedule, size: 12, color: _yellow),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    room['fromTime'].toString(),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "END",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: const Color.fromARGB(255, 175, 175, 175),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.schedule, size: 12, color: _yellow),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    room['toTime'].toString(),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Collapsible dropdown section for each status category
  Widget _buildStatusDropdown({
    required String title,
    required List<dynamic> rooms,
    bool initiallyExpanded = true,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: _shadows,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          iconColor: const Color(0xFF111827),
          collapsedIconColor: const Color(0xFF6B7280),
          title: Text(
            '$title (${rooms.length})',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: const Color(0xFF111827),
            ),
          ),
          children: rooms.isEmpty
              ? [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'No ${title.toLowerCase()} yet.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF9CA3AF),
                      ),
                    ),
                  ),
                ]
              : rooms.map((room) => _createRoom(room)).toList(),
        ),
      ),
    );
  }

  void _showRoom(dynamic room) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        snap: true,
        initialChildSize: 0.75,
        minChildSize: 0.1,
        maxChildSize: 1,
        snapSizes: const [0.5, 1],
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          alignment: Alignment.topCenter,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // drag bar
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),

              // header
              Row(
                spacing: 20,
                children: [
                  Text(
                    "Room ${room['roomInfo']['roomNumber'].toString()}",
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 30,
                    ),
                  ),
                  _status(room['status'].toString()),
                ],
              ),

              // short details
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // date
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Date",
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                        ),
                      ),
                      Row(
                        spacing: 5,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                            color: _yellow,
                          ),
                          Text(
                            DateFormat(
                              "MM/dd/yyyy",
                            ).format(DateTime.parse(room['date'])),
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                              color: const Color.fromARGB(255, 150, 150, 150),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // start time
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Start Time",
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                        ),
                      ),
                      Row(
                        spacing: 5,
                        children: [
                          Icon(Icons.schedule, size: 16, color: _yellow),
                          Text(
                            room['fromTime'].toString(),
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                              color: const Color.fromARGB(255, 150, 150, 150),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // end time
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "End Time",
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                        ),
                      ),
                      Row(
                        spacing: 5,
                        children: [
                          Icon(Icons.schedule, size: 16, color: _yellow),
                          Text(
                            room['toTime'].toString(),
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                              color: const Color.fromARGB(255, 150, 150, 150),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),

              // reason
              Text(
                "Reason",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    room['reason'].toString(),
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: const Color.fromARGB(255, 150, 150, 150),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final approvedRooms = _rooms
        .where((r) => r['status'].toString() == 'APPROVED')
        .toList();
    final pendingRooms = _rooms
        .where((r) => r['status'].toString() == 'PENDING')
        .toList();
    final declinedRooms = _rooms
        .where((r) => r['status'].toString() == 'REJECTED')
        .toList();

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(50),
        child: Container(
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
      ),
      body: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PAGE TITLE
            Text(
              'Welcome, $_username!',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                color: const Color(0xFF111827),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchRooms,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 100),
                  children: [
                    _buildStatusDropdown(
                      title: 'Approved Rooms',
                      rooms: approvedRooms,
                      initiallyExpanded: true,
                    ),
                    _buildStatusDropdown(
                      title: 'Pending Rooms',
                      rooms: pendingRooms,
                      initiallyExpanded: true,
                    ),
                    _buildStatusDropdown(
                      title: 'Declined Rooms',
                      rooms: declinedRooms,
                      initiallyExpanded: false,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
