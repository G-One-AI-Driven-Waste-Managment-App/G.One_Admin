import 'package:flutter/material.dart';
import '../services/admin_api_service.dart';

class CentersScreen extends StatefulWidget {
  const CentersScreen({super.key});
  @override
  State<CentersScreen> createState() => _CentersScreenState();
}

class _CentersScreenState extends State<CentersScreen> {
  List<dynamic> _centers = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final c = await AdminApiService.getCenters();
      setState(() { _centers = c; _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  void _showAddDialog() {
    final nameCtrl    = TextEditingController();
    final addressCtrl = TextEditingController();
    final latCtrl     = TextEditingController();
    final lngCtrl     = TextEditingController();
    final phoneCtrl   = TextEditingController();
    String type = 'Recycling';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Waste Center'),
        content: SizedBox(
          width: 450,
          child: StatefulBuilder(builder: (ctx, setLocal) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl,
                    decoration: _dec('Center Name *')),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: type,
                  decoration: _dec('Type *'),
                  items: ['Recycling', 'Biogas', 'W-to-E', 'Scrap Shop', 'General']
                      .map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => setLocal(() => type = v!),
                ),
                const SizedBox(height: 12),
                TextField(controller: addressCtrl,
                    decoration: _dec('Address')),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: TextField(controller: latCtrl,
                      keyboardType: TextInputType.number,
                      decoration: _dec('Latitude *'))),
                  const SizedBox(width: 12),
                  Expanded(child: TextField(controller: lngCtrl,
                      keyboardType: TextInputType.number,
                      decoration: _dec('Longitude *'))),
                ]),
                const SizedBox(height: 12),
                TextField(controller: phoneCtrl,
                    decoration: _dec('Phone')),
              ],
            );
          }),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1F8F5A)),
            onPressed: () async {
              if (nameCtrl.text.isEmpty || latCtrl.text.isEmpty || lngCtrl.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Name, lat and lng are required')));
                return;
              }
              Navigator.pop(context);
              await AdminApiService.addCenter({
                'name':      nameCtrl.text.trim(),
                'type':      type,
                'address':   addressCtrl.text.trim(),
                'latitude':  double.tryParse(latCtrl.text) ?? 0,
                'longitude': double.tryParse(lngCtrl.text) ?? 0,
                'phone':     phoneCtrl.text.trim(),
                'active':    true,
              });
              _load();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Center added'),
                    backgroundColor: Color(0xFF1F8F5A)));
              }
            },
            child: const Text('Add Center',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleActive(String id, bool current) async {
    await AdminApiService.updateCenter(id, {'active': !current});
    _load();
  }

  Future<void> _delete(String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete $name?'),
        content: const Text('This will permanently remove the waste center.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true) { await AdminApiService.deleteCenter(id); _load(); }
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
                  const Text('Waste Centers',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                        color: const Color(0xFFE8F6EF),
                        borderRadius: BorderRadius.circular(6)),
                    child: Text('${_centers.length} total',
                        style: const TextStyle(fontSize: 11, color: Color(0xFF1F8F5A), fontWeight: FontWeight.w600)),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1F8F5A)),
                    onPressed: _showAddDialog,
                    icon: const Icon(Icons.add, color: Colors.white, size: 16),
                    label: const Text('Add Center',
                        style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(width: 8),
                  IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: _centers.isEmpty
                  ? const Center(child: Text('No centers found'))
                  : SingleChildScrollView(
                      child: Table(
                        columnWidths: const {
                          0: FlexColumnWidth(2),
                          1: FlexColumnWidth(1.2),
                          2: FlexColumnWidth(2),
                          3: FlexColumnWidth(1.5),
                          4: FlexColumnWidth(1.2),
                          5: FlexColumnWidth(1),
                          6: FlexColumnWidth(2),
                        },
                        children: [
                          _header(['Name', 'Type', 'Address',
                              'Coordinates', 'Phone', 'Status', 'Actions']),
                          ..._centers.map((c) => _row(c)),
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Text(c, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[600])),
    )).toList(),
  );

  TableRow _row(Map<String, dynamic> c) {
    final active = c['active'] ?? true;
    return TableRow(
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0)))),
      children: [
        _cell(c['name'] ?? '-', bold: true),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
                color: const Color(0xFFDBEAFE),
                borderRadius: BorderRadius.circular(5)),
            child: Text(c['type'] ?? '-',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF2563EB))),
          ),
        ),
        _cell(c['address'] ?? '-', small: true),
        _cell('${(c['latitude'] ?? 0).toStringAsFixed(4)},\n${(c['longitude'] ?? 0).toStringAsFixed(4)}', small: true),
        _cell(c['phone'] ?? '-', small: true),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Switch(
            value: active,
            activeColor: const Color(0xFF1F8F5A),
            onChanged: (_) => _toggleActive(c['id'], active),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Wrap(spacing: 6, children: [
            _actionBtn('Delete', Colors.red,
                () => _delete(c['id'], c['name'] ?? 'center')),
          ]),
        ),
      ],
    );
  }

  Widget _cell(String text, {bool small = false, bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Text(text,
        style: TextStyle(
            fontSize: small ? 11 : 13,
            fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
            color: small ? Colors.grey[600] : null)),
  );

  Widget _actionBtn(String label, Color color, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
              border: Border.all(color: color.withOpacity(0.5)),
              borderRadius: BorderRadius.circular(6)),
          child: Text(label,
              style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500)),
        ),
      );

  InputDecoration _dec(String label) => InputDecoration(
    labelText: label,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  );
}
