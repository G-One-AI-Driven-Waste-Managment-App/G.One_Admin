import 'package:flutter/material.dart';
import '../services/admin_api_service.dart';
import '../widgets/stat_card.dart';

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key});
  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  Map<String, dynamic>? _stats;
  List<dynamic> _recentReports = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final stats   = await AdminApiService.getStats();
      final reports = await AdminApiService.getReports();
      setState(() {
        _stats         = stats;
        _recentReports = reports.take(5).toList();
        _loading       = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats grid
            GridView.count(
              crossAxisCount: 4,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.6,
              children: [
                StatCard(
                  label: 'Total Users',
                  value: '${_stats?['totalUsers'] ?? 0}',
                  icon: Icons.people,
                  color: const Color(0xFF3B82F6),
                  sub: 'registered citizens',
                ),
                StatCard(
                  label: 'Total Reports',
                  value: '${_stats?['totalReports'] ?? 0}',
                  icon: Icons.report_problem,
                  color: const Color(0xFFEF4444),
                  sub: '${_stats?['pendingReports'] ?? 0} pending',
                ),
                StatCard(
                  label: 'Pickups',
                  value: '${_stats?['scheduledPickups'] ?? 0}',
                  icon: Icons.local_shipping,
                  color: const Color(0xFF8B5CF6),
                  sub: 'scheduled',
                ),
                StatCard(
                  label: 'Active Centers',
                  value: '${_stats?['activeCenters'] ?? 0}',
                  icon: Icons.location_on,
                  color: const Color(0xFF1F8F5A),
                  sub: 'of ${_stats?['totalCenters'] ?? 0} total',
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Report status breakdown
            Row(
              children: [
                Expanded(
                  child: _statusCard('Pending',
                      _stats?['pendingReports'] ?? 0,
                      const Color(0xFFFEF3C7),
                      const Color(0xFFD97706)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statusCard('Assigned',
                      _stats?['assignedReports'] ?? 0,
                      const Color(0xFFDBEAFE),
                      const Color(0xFF2563EB)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statusCard('Resolved',
                      _stats?['resolvedReports'] ?? 0,
                      const Color(0xFFDCFCE7),
                      const Color(0xFF16A34A)),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Recent reports table
            Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Recent Reports',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w600)),
                        Text('Last 5',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[500])),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  if (_recentReports.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                          child: Text('No reports yet',
                              style: TextStyle(color: Colors.grey))),
                    )
                  else
                    Table(
                      columnWidths: const {
                        0: FlexColumnWidth(2),
                        1: FlexColumnWidth(3),
                        2: FlexColumnWidth(1.5),
                        3: FlexColumnWidth(1.5),
                      },
                      children: [
                        _tableHeader(
                            ['Citizen', 'Description', 'Status', 'Date']),
                        ..._recentReports.map((r) => _tableRow([
                              r['username'] ?? '-',
                              (r['description'] ?? '')
                                  .toString()
                                  .substring(0,
                                      (r['description'] ?? '').toString().length > 35
                                          ? 35
                                          : (r['description'] ?? '').toString().length),
                              r['status'] ?? 'Pending',
                              _formatDate(r['createdAt']),
                            ], status: r['status'])),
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

  Widget _statusCard(String label, dynamic count, Color bg, Color text) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 12, color: text, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text('$count',
              style: TextStyle(
                  fontSize: 28, fontWeight: FontWeight.w700, color: text)),
          Text('reports', style: TextStyle(fontSize: 11, color: text)),
        ],
      ),
    );
  }

  TableRow _tableHeader(List<String> cols) {
    return TableRow(
      decoration:
          const BoxDecoration(color: Color(0xFFF9FAFB)),
      children: cols
          .map((c) => Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                child: Text(c,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[600])),
              ))
          .toList(),
    );
  }

  TableRow _tableRow(List<String> cols, {String? status}) {
    return TableRow(
      children: cols.asMap().entries.map((e) {
        if (e.key == 2 && status != null) {
          return Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 10),
            child: _statusBadge(status),
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 10),
          child: Text(e.value,
              style: const TextStyle(fontSize: 13)),
        );
      }).toList(),
    );
  }

  Widget _statusBadge(String status) {
    Color bg, text;
    switch (status) {
      case 'Pending':
        bg = const Color(0xFFFEF3C7);
        text = const Color(0xFFD97706);
        break;
      case 'Assigned':
        bg = const Color(0xFFDBEAFE);
        text = const Color(0xFF2563EB);
        break;
      case 'Resolved':
        bg = const Color(0xFFDCFCE7);
        text = const Color(0xFF16A34A);
        break;
      default:
        bg = Colors.grey.shade100;
        text = Colors.grey.shade600;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(status,
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w600, color: text)),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return '-';
    try {
      final d = DateTime.parse(date.toString());
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return '-';
    }
  }
}
