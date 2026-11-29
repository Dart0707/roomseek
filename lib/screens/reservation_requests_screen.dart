
import 'package:flutter/material.dart';
import '../services/reservation_requests_service.dart';

class ReservationRequestsScreen extends StatefulWidget {
  final bool isActive;

  const ReservationRequestsScreen({super.key, required this.isActive});

  @override
  State<ReservationRequestsScreen> createState() =>
      _ReservationRequestsScreenState();
}

class _ReservationRequestsScreenState
    extends State<ReservationRequestsScreen> {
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
        ),
        content: Text('Are you sure you want to $action this reservation?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  status == 'APPROVED' ? Colors.green : Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(status == 'APPROVED' ? 'APPROVE' : 'REJECT'),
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
          content: Text('Reservation ${status.toLowerCase()} successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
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

  // SECTION HEADER
  Widget _sectionHeader(String title, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 14),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 22,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              count.toString(),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        ],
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
      margin: const EdgeInsets.only(bottom: 14),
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
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      reservation['idNum'] ?? '',
                      style: TextStyle(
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
                  color: _statusColor(status).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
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

          const Text(
            'REASON',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            reservation['reason'] ?? 'No reason provided.',
            style: const TextStyle(fontSize: 13, height: 1.4),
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
                    child: const Text('REJECT'),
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
                    child: const Text('APPROVE'),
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
              style: const TextStyle(fontSize: 12),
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
        title: const Text(
          'Reservation Requests',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
      ),

      body: FutureBuilder<List<dynamic>>(
        future: reservations,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Failed to load reservation requests.'),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _loadReservations();
                      });
                    },
                    child: const Text('RETRY'),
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

            final dateA = DateTime.tryParse(
                  a['createdAt']?.toString() ?? '',
                ) ??
                DateTime.fromMillisecondsSinceEpoch(0);

            final dateB = DateTime.tryParse(
                  b['createdAt']?.toString() ?? '',
                ) ??
                DateTime.fromMillisecondsSinceEpoch(0);

            return dateB.compareTo(dateA);
          });

          // SEPARATE REQUESTS
          final pendingRequests = requests
              .where((r) => r['status'] == 'PENDING')
              .toList();

          final completedRequests = requests
              .where(
                (r) => [
                  'APPROVED',
                  'REJECTED',
                  'CANCELLED',
                ].contains(r['status']),
              )
              .toList();

          return RefreshIndicator(
            onRefresh: _refreshReservations,
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                // PENDING SECTION
                _sectionHeader(
                  'Pending Requests',
                  pendingRequests.length,
                  Colors.white,
                ),

                if (pendingRequests.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 20),
                    child: Text(
                      'No pending requests.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                else
                  ...pendingRequests.map(
                    (request) => _reservationCard(
                      Map<String, dynamic>.from(request),
                    ),
                  ),

                const SizedBox(height: 20),

                // COMPLETED SECTION
                _sectionHeader(
                  'Completed Requests',
                  completedRequests.length,
                  Colors.white,
                ),

                if (completedRequests.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 20),
                    child: Text(
                      'No completed requests.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                else
                  ...completedRequests.map(
                    (request) => _reservationCard(
                      Map<String, dynamic>.from(request),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
