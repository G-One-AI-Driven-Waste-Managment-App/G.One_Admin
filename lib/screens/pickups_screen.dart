import 'package:flutter/material.dart';
import '../services/admin_api_service.dart';

class PickupsScreen extends StatefulWidget {
  const PickupsScreen({super.key});
  @override
  State<PickupsScreen> createState() => _PickupsScreenState();
}

class _PickupsScreenState extends State<PickupsScreen> {
  List<dynamic> _pickups = [];
  bool _loading = true;
  String _filter = 'All';

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final p = await AdminApiService.getPickups();
      setState(() { _pickups = p; _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  List<dynamic> get _filtered =>
      _filter == 'All' ? _pickups : _pickups.where((p) => p['status'] == _filter).toList();

  Future<void> _updateStatus(String id, String status) async {
    await AdminApiService.updatePickupStatus(id, status);
    _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Status updated to $status${status == 'Completed' ? ' — +30 pts to citizen' : ''}'),
        backgroundColor: status == 'Completed' ? const Color(0xFF16A34A) : Colors.orange,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Card(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  const Text('All Pickup Schedules',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  for (final f in ['All', 'Scheduled', 'Completed', 'Cancelled'])
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(f, style: const TextStyle(fontSize: 12)),
                        selected: _filter == f,
                        selectedColor: const Color(0xFFE8F6EF),
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    ),
                  const SizedBox(width: 8),
                  IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: _filtered.isEmpty
                  ? const Center(child: Text('No pickups found', style: TextStyle(color: Colors.grey)))
                  : SingleChildScrollView(
                      child: Table(
                        columnWidths: const {
                          0: FlexColumnWidth(1.5),
                          1: FlexColumnWidth(2),
                          2: FlexColumnWidth(1.5),
                          3: FlexColumnWidth(1.2),
                          4: FlexColumnWidth(2),
                        },
                        children: [
                          _header(['Citizen', 'Center', 'Date', 'Status', 'Actions']),
                          ..._filtered.map((p) => _row(p)),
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
    children: cols.map((c) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Text(c, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[600])),
    )).toList(),
  );

  TableRow _row(Map<String, dynamic> p) {
    final status = p['status'] ?? 'Scheduled';
    return TableRow(
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0)))),
      children: [
        _cell(p['username'] ?? '-'),
        _cell(p['centerName'] ?? '-'),
        _cell(_formatDate(p['pickupDate'])),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: _badge(status),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: status == 'Scheduled'
              ? Wrap(spacing: 6, children: [
                  _actionBtn('Approve', const Color(0xFF16A34A),
                      () => _updateStatus(p['id'], 'Completed')),
                  _actionBtn('Reject', Colors.red,
                      () => _updateStatus(p['id'], 'Cancelled')),
                ])
              : Text(status == 'Completed' ? 'Done' : 'Cancelled',
                  style: TextStyle(fontSize: 12, color: Colors.grey[400])),
        ),
      ],
    );
  }

  Widget _cell(String text) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Text(text, style: const TextStyle(fontSize: 13)),
  );

  Widget _badge(String status) {
    Color bg, text;
    switch (status) {
      case 'Scheduled': bg = const Color(0xFFDBEAFE); text = const Color(0xFF2563EB); break;
      case 'Completed': bg = const Color(0xFFDCFCE7); text = const Color(0xFF16A34A); break;
      case 'Cancelled': bg = Colors.red.shade50; text = Colors.red.shade700; break;
      default: bg = Colors.grey.shade100; text = Colors.grey.shade600;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: text)),
    );
  }

  Widget _actionBtn(String label, Color color, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
              border: Border.all(color: color.withOpacity(0.5)),
              borderRadius: BorderRadius.circular(6)),
          child: Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500)),
        ),
      );

  String _formatDate(dynamic date) {
    if (date == null) return '-';
    try {
      final d = DateTime.parse(date.toString());
      return '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';
    } catch (_) { return '-'; }
  }
}
