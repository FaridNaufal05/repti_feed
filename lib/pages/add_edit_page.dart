import 'package:flutter/material.dart';
import '../models/pet.dart';
import '../services/storage_service.dart';

class AddEditPage extends StatefulWidget {
  final Pet? pet; // null = tambah baru
  const AddEditPage({super.key, this.pet});

  @override
  State<AddEditPage> createState() => _AddEditPageState();
}

class _AddEditPageState extends State<AddEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _storage = StorageService();
  late final TextEditingController _name;
  late final TextEditingController _species;
  late final TextEditingController _interval;
  late final TextEditingController _food;
  late final TextEditingController _notes;
  late DateTime _lastFed;

  bool get _isEdit => widget.pet != null;

  @override
  void initState() {
    super.initState();
    final p = widget.pet;
    _name = TextEditingController(text: p?.name ?? '');
    _species = TextEditingController(text: p?.species ?? '');
    _interval = TextEditingController(text: (p?.intervalDays ?? 7).toString());
    _food = TextEditingController(text: p?.food ?? '');
    _notes = TextEditingController(text: p?.notes ?? '');
    _lastFed = p?.lastFed ?? DateTime.now();
  }

  @override
  void dispose() {
    _name.dispose();
    _species.dispose();
    _interval.dispose();
    _food.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _lastFed,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _lastFed = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final Pet pet;
    if (_isEdit) {
      pet = widget.pet!
        ..name = _name.text.trim()
        ..species = _species.text.trim()
        ..intervalDays = int.parse(_interval.text)
        ..lastFed = _lastFed
        ..food = _food.text.trim()
        ..notes = _notes.text.trim();
    } else {
      pet = Pet(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _name.text.trim(),
        species: _species.text.trim(),
        intervalDays: int.parse(_interval.text),
        lastFed: _lastFed,
        food: _food.text.trim(),
        notes: _notes.text.trim(),
        history: [_lastFed],
      );
    }

    await _storage.upsertPet(pet);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  InputDecoration _dec(String label, IconData icon) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c, width: w),
        );
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: border(Colors.green.shade100),
      enabledBorder: border(Colors.green.shade100),
      focusedBorder: border(Colors.green.shade600, 2),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10, left: 4),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.green.shade800,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    const speciesOptions = [
      'Ball Python',
      'Leopard Gecko',
      'Bearded Dragon',
      'Kura-kura',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Hewan' : 'Tambah Hewan'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text('Simpan'),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _section('🐾 Identitas'),
            TextFormField(
              controller: _name,
              decoration: _dec('Nama hewan', Icons.badge),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _species,
              decoration: _dec('Jenis', Icons.category),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Jenis wajib diisi' : null,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final s in speciesOptions)
                  ActionChip(
                    label: Text(s),
                    onPressed: () => setState(() => _species.text = s),
                  ),
              ],
            ),
            _section('⏰ Jadwal Makan'),
            TextFormField(
              controller: _interval,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: _dec('Interval makan (hari)', Icons.repeat),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                if (n == null || n < 1) return 'Isi angka minimal 1';
                return null;
              },
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final d in [1, 2, 3, 7, 14])
                  ChoiceChip(
                    label: Text('$d hari'),
                    selected: _interval.text == '$d',
                    onSelected: (_) => setState(() => _interval.text = '$d'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: Colors.green.shade100),
                  borderRadius: BorderRadius.circular(16),
                ),
                leading: Icon(Icons.calendar_month, color: Colors.green.shade700),
                title: const Text('Terakhir diberi makan'),
                subtitle: Text(formatDate(_lastFed)),
                trailing: const Icon(Icons.edit_calendar),
                onTap: _pickDate,
              ),
            ),
            _section('🍽️ Detail Tambahan'),
            TextFormField(
              controller: _food,
              decoration: _dec('Jenis pakan (mis. Mencit, Jangkrik)', Icons.restaurant),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              decoration: _dec('Catatan', Icons.notes),
            ),
          ],
        ),
      ),
    );
  }
}