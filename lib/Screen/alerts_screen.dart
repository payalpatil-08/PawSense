
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:paw_sense/Screen/vaccination_store.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({
    super.key,
    required this.store,
  });

  final VaccinationStore store;

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  static const Color background = Color(0xFFF7F1E8);
  static const Color card = Color(0xFFFFFEFB);
  static const Color brown = Color(0xFF4B362C);
  static const Color brownLight = Color(0xFF8B6B55);
  static const Color green = Color(0xFF709A68);
  static const Color border = Color(0xFFE9DED0);

  final Set<String> _readAlerts = {};
  final Set<String> _dismissedAlerts = {};

  String _statusFor(VaccinationRecord record) {
    if (record.isAdministered) return 'Completed';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return record.dateOnly.isBefore(today) ? 'Overdue' : 'Upcoming';
  }

  String _alertId(VaccinationRecord record) {
    return 'vaccination_${record.id}';
  }

  List<VaccinationRecord> _getAlerts() {
    final records = widget.store.records.where((record) {
      final status = _statusFor(record);
      final id = _alertId(record);

      return status != 'Completed' && !_dismissedAlerts.contains(id);
    }).toList();

    records.sort((a, b) {
      final aOverdue = _statusFor(a) == 'Overdue';
      final bOverdue = _statusFor(b) == 'Overdue';

      if (aOverdue != bOverdue) {
        return aOverdue ? -1 : 1;
      }

      return a.date.compareTo(b.date);
    });

    return records;
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  void _markAllAsRead(List<VaccinationRecord> records) {
    setState(() {
      for (final record in records) {
        _readAlerts.add(_alertId(record));
      }
    });
  }

  void _clearAlerts(List<VaccinationRecord> records) {
    setState(() {
      for (final record in records) {
        _dismissedAlerts.add(_alertId(record));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: background,
      child: AnimatedBuilder(
        animation: widget.store,
        builder: (context, _) {
          final alerts = _getAlerts();

          final unreadCount = alerts.where(
                (record) => !_readAlerts.contains(_alertId(record)),
          ).length;

          return LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 600;

              return SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 18 : 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notifications & Health Alerts',
                          style: GoogleFonts.dmSans(
                            fontSize: isMobile ? 24 : 26,
                            fontWeight: FontWeight.w800,
                            color: brown,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Stay informed about your pet’s vaccination reminders and pending care.',
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            color: brownLight,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 22),

                        Row(
                          children: [
                            Expanded(
                              child: _countCard(
                                'Total alerts',
                                alerts.length,
                                Icons.notifications_outlined,
                                brownLight,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _countCard(
                                'Unread',
                                unreadCount,
                                Icons.mark_email_unread_outlined,
                                green,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 22),

                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Your alerts',
                                style: GoogleFonts.dmSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: brown,
                                ),
                              ),
                            ),
                            if (alerts.isNotEmpty)
                              PopupMenuButton<String>(
                                tooltip: 'Alert actions',
                                onSelected: (value) {
                                  if (value == 'read') {
                                    _markAllAsRead(alerts);
                                  } else if (value == 'clear') {
                                    _clearAlerts(alerts);
                                  }
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: 'read',
                                    child: Text('Mark all as read'),
                                  ),
                                  PopupMenuItem(
                                    value: 'clear',
                                    child: Text('Clear alerts'),
                                  ),
                                ],
                              ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        if (alerts.isEmpty)
                          _emptyState()
                        else
                          ...alerts.map((record) {
                            final id = _alertId(record);
                            final isRead = _readAlerts.contains(id);

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _alertCard(
                                record,
                                isRead,
                                    () {
                                  setState(() {
                                    _readAlerts.add(id);
                                  });
                                },
                              ),
                            );
                          }),

                        const SizedBox(height: 12),

                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F1E4),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.info_outline,
                                color: green,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Vaccination alerts are generated from dates entered in your Vaccination Tracker. Confirm all vaccination schedules with your veterinarian.',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 12,
                                    color: brown,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _countCard(
      String title,
      int count,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: GoogleFonts.dmSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: brown,
                  ),
                ),
                Text(
                  title,
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: brownLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _alertCard(
      VaccinationRecord record,
      bool isRead,
      VoidCallback onMarkRead,
      ) {
    final status = _statusFor(record);
    final isOverdue = status == 'Overdue';

    final color = isOverdue
        ? const Color(0xFFB85C65)
        : const Color(0xFF66869A);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isRead ? card : const Color(0xFFFFFCF5),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isRead ? border : color.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isOverdue
                  ? Icons.warning_amber_rounded
                  : Icons.event_available_outlined,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isOverdue
                            ? 'Vaccination overdue'
                            : 'Upcoming vaccination',
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: brown,
                        ),
                      ),
                    ),
                    if (!isRead)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: green,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  '${record.name} · Dose ${record.doseNumber}',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: brown,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isOverdue
                      ? 'Scheduled date was ${_formatDate(record.date)}.'
                      : 'Scheduled for ${_formatDate(record.date)}.',
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: brownLight,
                    height: 1.4,
                  ),
                ),
                if (!isRead) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: onMarkRead,
                      style: TextButton.styleFrom(
                        foregroundColor: green,
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text('Mark as read'),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 8),
                  Text(
                    'Read',
                    style: GoogleFonts.dmSans(
                      color: green,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 40,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.notifications_none_rounded,
            size: 44,
            color: green,
          ),
          const SizedBox(height: 12),
          Text(
            'You’re all caught up!',
            style: GoogleFonts.dmSans(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: brown,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'There are no pending vaccination alerts right now.',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              fontSize: 12,
              color: brownLight,
            ),
          ),
        ],
      ),
    );
  }
}
