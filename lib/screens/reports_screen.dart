import 'package:flutter/material.dart';
import '../services/admin_api_service.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  List<dynamic> _reports = [];
  List<dynamic> _centers = [];
  bool _loading = true;
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final reports = await AdminApiService.getReports();
      final centers = await AdminApiService.getCenters();
      setState(() {
        _reports = reports;
        _centers = centers;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  List<dynamic> get _filtered {
    if (_filter == 'All') return _reports;
    return _reports.where((r) => r['status'] == _filter).toList();
  }

  Future<void> _assignReport(Map<String, dynamic> report) async {
    final centers = _centers.where((c) => c['active'] == true).toList();
    String? selected = report['nearestCenter'];

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Assign to Waste Center'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Report: ${report['description']}',
                  style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 8),
              if (report['nearestCenter'] != null)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F6EF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.gps_fixed,
                          color: Color(0xFF1F8F5A), size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Nearest: ${report['nearestCenter']} (${report['nearestDistanceKm']} km)',
                        style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF1F8F5A),
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              StatefulBuilder(builder: (ctx, setLocal) {
                return DropdownButtonFormField<String>(
                  value: centers.any((c) => c['name'] == selected)
                      ? selected
                      : null,
                  decoration: InputDecoration(
                    labelText: 'Select Center',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: centers.map<DropdownMenuItem<String>>((c) {
                    return DropdownMenuItem(
                      value: c['name'] as String,
                      child: Text(c['name'] as String),
                    );
                  }).toList(),
                  onChanged: (v) {
                    selected = v;
                    setLocal(() {});
                  },
                );
              }),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1F8F5A)),
            onPressed: () async {
              if (selected == null) return;
              Navigator.pop(context);
              await AdminApiService.assignReport(
                  report['id'] as String, selected!);
              _load();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('Assigned to $selected'),
                  backgroundColor: const Color(0xFF1F8F5A),
                ));
              }
            },
            child: const Text('Assign',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _resolve(String id) async {
    await AdminApiService.resolveReport(id);
    _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Marked as Resolved — +100 pts to citizen'),
        backgroundColor: Color(0xFF16A34A),
      ));
    }
  }

  Future<void> _delete(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Report'),
        content: const Text('Are you sure?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true) {
      await AdminApiService.deleteReport(id);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Card(
        child: Column(
          children: [
            // Header + filter chips
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  const Text('All Waste Reports',
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  for (final f in ['All', 'Pending', 'Assigned', 'Resolved'])
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(f, style: const TextStyle(fontSize: 12)),
                        selected: _filter == f,
                        selectedColor: const Color(0xFFE8F6EF),
                        onSelected: (_) =>
                            setState(() => _filter = f),
                      ),
                    ),
                  const SizedBox(width: 12),
                  IconButton(
                      onPressed: _load,
                      icon: const Icon(Icons.refresh),
                      tooltip: 'Refresh'),
                ],
              ),
            ),
            const Divider(height: 1),
            // Table
            Expanded(
              child: _filtered.isEmpty
                  ? const Center(
                      child: Text('No reports',
                          style: TextStyle(color: Colors.grey)))
                  : SingleChildScrollView(
                      child: Table(
                        columnWidths: const {
                          0: FlexColumnWidth(1.5),
                          1: FlexColumnWidth(3),
                          2: FlexColumnWidth(1.5),
                          3: FlexColumnWidth(1.5),
                          4: FlexColumnWidth(1.5),
                          5: FlexColumnWidth(2.5),
                        },
                        children: [
                          _header(['Citizen', 'Description',
                              'GPS', 'Status', 'Assigned To', 'Actions']),
                          ..._filtered.map((r) => _row(r)),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  TableRow _header(List<String> cols) => TableRow(
        decoration: const BoxDecoration(color: Color(0xFFF9FAFB)),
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

  TableRow _row(Map<String, dynamic> r) {
    final status = r['status'] ?? 'Pending';
    return TableRow(
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0)))),
      children: [
        _cell(r['username'] ?? '-'),
        _cell(
            (r['description'] ?? '').toString().length > 40
                ? '${r['description'].toString().substring(0, 40)}…'
                : r['description'] ?? '-'),
        _cell(
            '${(r['latitude'] ?? 0).toStringAsFixed(3)},\n${(r['longitude'] ?? 0).toStringAsFixed(3)}',
            small: true),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: _badge(status),
        ),
        _cell(r['assignedCenter'] ?? '-', small: true),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              if (status == 'Pending')
                _actionBtn('Assign', const Color(0xFF2563EB),
                    () => _assignReport(r)),
              if (status == 'Assigned')
                _actionBtn('Resolve', const Color(0xFF16A34A),
                    () => _resolve(r['id'] as String)),
              _actionBtn('Delete', Colors.red,
                  () => _delete(r['id'] as String)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _cell(String text, {bool small = false}) => Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Text(text,
            style: TextStyle(
                fontSize: small ? 11 : 13,
                color: small ? Colors.grey[600] : null)),
      );

  Widget _badge(String status) {
    Color bg, text;
    switch (status) {
      case 'Pending':
        bg = const Color(0xFFFEF3C7); text = const Color(0xFFD97706); break;
      case 'Assigned':
        bg = const Color(0xFFDBEAFE); text = const Color(0xFF2563EB); break;
      case 'Resolved':
        bg = const Color(0xFFDCFCE7); text = const Color(0xFF16A34A); break;
      default:
        bg = Colors.grey.shade100; text = Colors.grey.shade600;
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

  Widget _actionBtn(String label, Color color, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            border: Border.all(color: color.withOpacity(0.5)),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w500)),
        ),
      );
}
