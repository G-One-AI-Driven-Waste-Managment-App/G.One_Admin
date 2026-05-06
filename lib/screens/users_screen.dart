import 'package:flutter/material.dart';
import '../services/admin_api_service.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});
  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  List<dynamic> _users = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final users = await AdminApiService.getUsers();
      setState(() { _users = users; _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  void _showHistory(Map<String, dynamic> user) {
    final history = user['history'] as List? ?? [];
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('${user['username']} — Activity History'),
        content: SizedBox(
          width: 500, height: 400,
          child: history.isEmpty
              ? const Center(child: Text('No activity yet'))
              : ListView.separated(
                  itemCount: history.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final h = history[i] as Map<String, dynamic>;
                    final isReport = h['type'] == 'Report';
                    return ListTile(
                      leading: Icon(
                        isReport ? Icons.report_problem : Icons.local_shipping,
                        color: isReport ? Colors.orange : Colors.purple,
                        size: 20,
                      ),
                      title: Text(h['description'] ?? '-',
                          style: const TextStyle(fontSize: 13)),
                      subtitle: Text(
                          '${h['type']} • ${h['status']} • ${_formatDate(h['date'])}',
                          style: const TextStyle(fontSize: 11)),
                      trailing: _badge(h['status'] ?? '-'),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
        ],
      ),
    );
  }

  Future<void> _adjustPoints(String userId, int delta, String label) async {
    await AdminApiService.updatePoints(userId, delta);
    _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$label points updated'), backgroundColor: const Color(0xFF1F8F5A)),
      );
    }
  }

  Future<void> _deleteUser(String userId, String username) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete $username?'),
        content: const Text('This will permanently delete the user and all their data.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true) { await AdminApiService.deleteUser(userId); _load(); }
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
                  const Text('All Users — Leaderboard',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text('${_users.length} registered',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                  const SizedBox(width: 12),
                  IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: _users.isEmpty
                  ? const Center(child: Text('No users found'))
                  : SingleChildScrollView(
                      child: Table(
                        columnWidths: const {
                          0: FixedColumnWidth(40),
                          1: FlexColumnWidth(1.5),
                          2: FlexColumnWidth(1.5),
                          3: FlexColumnWidth(1),
                          4: FlexColumnWidth(1),
                          5: FlexColumnWidth(1),
                          6: FlexColumnWidth(1),
                          7: FlexColumnWidth(1),
                          8: FlexColumnWidth(2),
                        },
                        children: [
                          _header(['#', 'Username', 'Email',
                              'Points', 'Level', 'Streak',
                              'Reports', 'Pickups', 'Actions']),
                          ..._users.asMap().entries.map((e) => _row(e.key + 1, e.value)),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Text(c, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[600])),
    )).toList(),
  );

  TableRow _row(int rank, Map<String, dynamic> u) {
    return TableRow(
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0)))),
      children: [
        // Rank
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Text('$rank',
              style: TextStyle(fontSize: 13, color: rank <= 3 ? const Color(0xFFD97706) : Colors.grey[600],
                  fontWeight: rank <= 3 ? FontWeight.w700 : FontWeight.w400)),
        ),
        // Username
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(children: [
            CircleAvatar(radius: 14, backgroundColor: const Color(0xFFE8F6EF),
                child: Text((u['username'] ?? '?').toString().substring(0, 1).toUpperCase(),
                    style: const TextStyle(fontSize: 12, color: Color(0xFF1F8F5A), fontWeight: FontWeight.w600))),
            const SizedBox(width: 8),
            Text(u['username'] ?? '-', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          ]),
        ),
        _cell(u['email'] ?? '-', small: true),
        // Points with badge
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Text('${u['points'] ?? 0}',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1F8F5A))),
        ),
        // Level
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: const Color(0xFFDBEAFE), borderRadius: BorderRadius.circular(6)),
            child: Text('Lv ${u['level'] ?? 1}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF2563EB))),
          ),
        ),
        // Streak
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(children: [
            const Icon(Icons.local_fire_department, color: Colors.orange, size: 14),
            const SizedBox(width: 2),
            Text('${u['streak'] ?? 0}', style: const TextStyle(fontSize: 13)),
          ]),
        ),
        _cell('${u['totalReports'] ?? 0}'),
        _cell('${u['totalPickups'] ?? 0}'),
        // Actions
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Wrap(spacing: 6, runSpacing: 4, children: [
            _actionBtn('History', Colors.purple, () => _showHistory(u)),
            _actionBtn('+50 pts', const Color(0xFF1F8F5A),
                () => _adjustPoints(u['id'], 50, u['username'])),
            _actionBtn('Delete', Colors.red,
                () => _deleteUser(u['id'], u['username'])),
          ]),
        ),
      ],
    );
  }

  Widget _cell(String text, {bool small = false}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    child: Text(text, style: TextStyle(fontSize: small ? 11 : 13, color: small ? Colors.grey[600] : null)),
  );

  Widget _badge(String status) {
    Color bg, text;
    switch (status) {
      case 'Pending': bg = const Color(0xFFFEF3C7); text = const Color(0xFFD97706); break;
      case 'Assigned': bg = const Color(0xFFDBEAFE); text = const Color(0xFF2563EB); break;
      case 'Resolved': bg = const Color(0xFFDCFCE7); text = const Color(0xFF16A34A); break;
      case 'Completed': bg = const Color(0xFFDCFCE7); text = const Color(0xFF16A34A); break;
      case 'Cancelled': bg = Colors.red.shade50; text = Colors.red.shade700; break;
      case 'Scheduled': bg = const Color(0xFFDBEAFE); text = const Color(0xFF2563EB); break;
      default: bg = Colors.grey.shade100; text = Colors.grey.shade600;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
      child: Text(status, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: text)),
    );
  }

  Widget _actionBtn(String label, Color color, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
              border: Border.all(color: color.withOpacity(0.5)),
              borderRadius: BorderRadius.circular(6)),
          child: Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500)),
        ),
      );

  String _formatDate(dynamic date) {
    if (date == null) return '-';
    try {
      final d = DateTime.parse(date.toString());
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) { return '-'; }
  }
}
