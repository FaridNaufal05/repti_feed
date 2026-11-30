import 'package:flutter/material.dart';
import '../models/pet.dart';
import '../services/storage_service.dart';
import 'add_edit_page.dart';

class DetailPage extends StatefulWidget {
  final String petId;
  const DetailPage({super.key, required this.petId});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final _storage = StorageService();
  Pet? _pet;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final pet = await _storage.getById(widget.petId);
    if (!mounted) return;
    setState(() => _pet = pet);
  }

  Future<void> _feedNow() async {
    final pet = _pet!;
    final now = DateTime.now();
    pet.lastFed = now;
    pet.history.insert(0, now);
    await _storage.upsertPet(pet);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('${pet.name} sudah diberi makan ✅'),
      ),
    );
  }

  Future<void> _edit() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddEditPage(pet: _pet)),
    );
    if (changed == true) _load();
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus hewan?'),
        content: Text('Data ${_pet!.name} akan dihapus permanen.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true) {
      await _storage.deletePet(widget.petId);
      if (!mounted) return;
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pet = _pet;
    if (pet == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(pet.name),
        backgroundColor: pet.statusColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(onPressed: _edit, icon: const Icon(Icons.edit)),
          IconButton(onPressed: _delete, icon: const Icon(Icons.delete)),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _header(pet),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _infoCard(pet),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _feedNow,
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Sudah diberi makan hari ini'),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Icon(Icons.history),
                    const SizedBox(width: 8),
                    const Text(
                      'Riwayat Makan',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    Chip(
                      label: Text('${pet.history.length}x'),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _historyCard(pet),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(Pet pet) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
      decoration: BoxDecoration(
        color: pet.statusColor,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.25),
              shape: BoxShape.circle,
            ),
            child: Text(pet.emoji, style: const TextStyle(fontSize: 52)),
          ),
          const SizedBox(height: 12),
          Text(
            pet.statusText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Jadwal berikutnya: ${formatDate(pet.nextFeeding)}',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: pet.progress,
              minHeight: 10,
              color: Colors.white,
              backgroundColor: Colors.white24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(Pet pet) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.green.shade100),
      ),
      child: Column(
        children: [
          _info(Icons.category, 'Jenis', pet.species),
          const Divider(height: 1),
          _info(Icons.repeat, 'Interval', 'Setiap ${pet.intervalDays} hari'),
          const Divider(height: 1),
          _info(Icons.restaurant, 'Pakan', pet.food.isEmpty ? '-' : pet.food),
          const Divider(height: 1),
          _info(Icons.notes, 'Catatan', pet.notes.isEmpty ? '-' : pet.notes),
        ],
      ),
    );
  }

  Widget _info(IconData icon, String label, String value) => ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade50,
          child: Icon(icon, color: Colors.green.shade700, size: 20),
        ),
        title: Text(label,
            style: const TextStyle(fontSize: 12, color: Colors.black54)),
        subtitle: Text(value,
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.black87)),
      );

  Widget _historyCard(Pet pet) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.green.shade100),
      ),
      child: pet.history.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(20),
              child: Text('Belum ada riwayat.'),
            )
          : Column(
              children: [
                for (var i = 0; i < pet.history.length; i++)
                  ListTile(
                    dense: true,
                    leading: Icon(
                      i == 0 ? Icons.check_circle : Icons.circle_outlined,
                      color: Colors.green.shade600,
                    ),
                    title: Text(formatDate(pet.history[i])),
                    trailing: i == 0
                        ? Chip(
                            label: const Text('Terbaru'),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: Colors.green.shade50,
                          )
                        : null,
                  ),
              ],
            ),
    );
  }
}