import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/reservation_requests_service.dart';

class ReservationRequestsScreen extends StatefulWidget {
  final bool isActive;

  const ReservationRequestsScreen({super.key, required this.isActive});

  @override
  State<ReservationRequestsScreen> createState() =>
      _ReservationRequestsScreenState();
}

class _ReservationRequestsScreenState extends State<ReservationRequestsScreen> {
  late Future<List<dynamic>> reservations;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  @override
  void didUpdateWidget(covariant ReservationRequestsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isActive && !oldWidget.isActive) {
      _refreshReservations();
    }
  }

  void _loadReservations() {
    reservations = ReservationRequestsService.getReservations();
  }

  Future<void> _refreshReservations() async {
    setState(() {
      _loadReservations();
    });

    await reservations;
  }

  // CONFIRM AND UPDATE RESERVATION STATUS
  Future<void> _updateReservationStatus(
    String reservationId,
    String status,
  ) async {
    final action = status == 'APPROVED' ? 'approve' : 'reject';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '${status == 'APPROVED' ? 'Approve' : 'Reject'} Reservation?',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Are you sure you want to $action this reservation?',
          style: GoogleFonts.plusJakartaSans(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('CANCEL', style: GoogleFonts.plusJakartaSans()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: status == 'APPROVED' ? Colors.green : Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(
              status == 'APPROVED' ? 'APPROVE' : 'REJECT',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isUpdating = true;
    });

    try {
      await ReservationRequestsService.updateReservationStatus(
        reservationId: reservationId,
        status: status,
      );

      if (!mounted) return;

      setState(() {
        _loadReservations();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Reservation ${status.toLowerCase()} successfully!',
            style: GoogleFonts.plusJakartaSans(),
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
            style: GoogleFonts.plusJakartaSans(),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  // STATUS COLORS
  Color _statusColor(String status) {
    switch (status) {
      case 'PENDING':
        return Colors.orange;
      case 'APPROVED':
        return Colors.green;
      case 'REJECTED':
        return Colors.red;
      case 'CANCELLED':
        return Colors.grey;
      default:
        return Colors.black;
    }
  }

  // COLLAPSIBLE DROPDOWN SECTION (Matches HomeScreen style)
  Widget _buildRequestsDropdown({
    required String title,
    required List<dynamic> items,
    bool initiallyExpanded = true,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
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
            '$title (${items.length})',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: const Color(0xFF111827),
            ),
          ),
          children: items.isEmpty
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
              : items
                    .map(
                      (request) =>
                          _reservationCard(Map<String, dynamic>.from(request)),
                    )
                    .toList(),
        ),
      ),
    );
  }

  // RESERVATION CARD
  Widget _reservationCard(Map<String, dynamic> reservation) {
    final user = reservation['userInfo'] ?? {};
    final room = reservation['roomInfo'] ?? {};

    final status = reservation['status'] ?? 'PENDING';
    final reservationId = reservation['reservationId']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // REQUESTOR DETAILS
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFF222222),
                child: Icon(Icons.person, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user['name'] ?? 'Unknown Requestor',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      reservation['idNum'] ?? '',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _statusColor(status).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: GoogleFonts.plusJakartaSans(
                    color: _statusColor(status),
                    fontWeight: FontWeight.w800,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),
          Divider(color: Colors.grey.shade200),
          const SizedBox(height: 12),

          // ROOM DETAILS
          _info(
            Icons.meeting_room_outlined,
            'Room ${room['roomNumber'] ?? 'N/A'}',
          ),

          _info(
            Icons.location_on_outlined,
            '${room['building'] ?? 'N/A'} • Floor ${room['floor'] ?? 'N/A'}',
          ),

          // DATE AND TIME
          _info(
            Icons.calendar_today_outlined,
            _formatDate(reservation['date']),
          ),

          _info(
            Icons.access_time,
            '${reservation['fromTime'] ?? ''} - ${reservation['toTime'] ?? ''}',
          ),

          const SizedBox(height: 12),

          Text(
            'REASON',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            reservation['reason'] ?? 'No reason provided.',
            style: GoogleFonts.plusJakartaSans(fontSize: 13, height: 1.4),
          ),

          // ACTION BUTTONS
          if (status == 'PENDING') ...[
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isUpdating || reservationId.isEmpty
                        ? null
                        : () => _updateReservationStatus(
                            reservationId,
                            'REJECTED',
                          ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'REJECT',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isUpdating || reservationId.isEmpty
                        ? null
                        : () => _updateReservationStatus(
                            reservationId,
                            'APPROVED',
                          ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF222222),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      'APPROVE',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // DATE FORMAT
  String _formatDate(String? date) {
    if (date == null || date.isEmpty) return 'N/A';

    try {
      final parsedDate = DateTime.parse(date);

      return '${_monthName(parsedDate.month)} '
          '${parsedDate.day}, ${parsedDate.year}';
    } catch (e) {
      return date;
    }
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return months[month - 1];
  }

  // INFORMATION ROW
  Widget _info(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.plusJakartaSans(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: Text(
          'Reservation Requests',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: reservations,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Failed to load reservation requests.',
                    style: GoogleFonts.plusJakartaSans(),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _loadReservations();
                      });
                    },
                    child: Text('RETRY', style: GoogleFonts.plusJakartaSans()),
                  ),
                ],
              ),
            );
          }

          // GET AND SORT REQUESTS
          final requests = List<dynamic>.from(snapshot.data ?? []);

          const statusPriority = {
            'PENDING': 0,
            'APPROVED': 1,
            'REJECTED': 2,
            'CANCELLED': 3,
          };

          requests.sort((a, b) {
            final statusA = statusPriority[a['status']] ?? 99;
            final statusB = statusPriority[b['status']] ?? 99;

            if (statusA != statusB) {
              return statusA.compareTo(statusB);
            }

            final dateA =
                DateTime.tryParse(a['createdAt']?.toString() ?? '') ??
                DateTime.fromMillisecondsSinceEpoch(0);

            final dateB =
                DateTime.tryParse(b['createdAt']?.toString() ?? '') ??
                DateTime.fromMillisecondsSinceEpoch(0);

            return dateB.compareTo(dateA);
          });

          // SEPARATE REQUESTS
          final pendingRequests = requests
              .where((r) => r['status'] == 'PENDING')
              .toList();

          final completedRequests = requests
              .where(
                (r) =>
                    ['APPROVED', 'REJECTED', 'CANCELLED'].contains(r['status']),
              )
              .toList();

          return RefreshIndicator(
            onRefresh: _refreshReservations,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 100),
              children: [
                _buildRequestsDropdown(
                  title: 'Pending Requests',
                  items: pendingRequests,
                  initiallyExpanded: true,
                ),
                _buildRequestsDropdown(
                  title: 'Completed Requests',
                  items: completedRequests,
                  initiallyExpanded: false,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
