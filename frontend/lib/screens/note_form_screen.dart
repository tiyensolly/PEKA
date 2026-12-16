import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../core/theme/app_theme.dart';
import '../models/daily_log_model.dart';
import '../services/api_service.dart';
import '../widgets/stress_face.dart';
import 'camera_capture_screen.dart';

class NoteFormScreen extends StatefulWidget {
  final int initialStressLevel;
  final DailyLogModel? existingLog;

  const NoteFormScreen({
    super.key,
    this.initialStressLevel = 3,
    this.existingLog,
  });

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  late int _stressLevel;
  late DateTime _selectedDate;
  bool _ateBreakfast = false;
  bool _ateLunch = false;
  bool _ateDinner = false;
  final Set<String> _symptoms = {'Tidak ada'};
  int _severity = 2; // 1=Ringan, 2=Sedang, 3=Berat
  final Set<String> _triggers = {};
  final _noteCtrl = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  XFile? _pickedPhoto;
  Uint8List? _pickedPhotoBytes;
  bool _removeExistingPhoto = false;
  bool _isSaving = false;

  static const _symptomOptions = [
    ('Nyeri ulu hati', Icons.local_fire_department_outlined),
    ('Mual', Icons.sentiment_dissatisfied_outlined),
    ('Kembung', Icons.air),
    ('Asam naik', Icons.arrow_upward),
    ('Perut perih', Icons.bolt_outlined),
    ('Tidak ada', Icons.close),
  ];
  static const _severityOptions = [(1, 'Ringan'), (2, 'Sedang'), (3, 'Berat')];
  static const _triggerOptions = [
    'Hubungan',
    'Tugas',
    'Keuangan',
    'Kurang tidur',
    'Ujian',
    'Organisasi',
  ];

  @override
  void initState() {
    super.initState();
    final log = widget.existingLog;
    if (log != null) {
      _stressLevel = log.stressLevel;
      _selectedDate = DateTime.tryParse(log.logDate) ?? DateTime.now();
      _ateBreakfast = log.ateBreakfast;
      _ateLunch = log.ateLunch;
      _ateDinner = log.ateDinner;
      _symptoms
        ..clear()
        ..addAll(log.symptoms.isEmpty ? ['Tidak ada'] : log.symptoms);
      _severity = log.symptomSeverity > 0 ? log.symptomSeverity : 2;
      _triggers.addAll(log.triggers);
      _noteCtrl.text = log.note ?? '';
    } else {
      _stressLevel = widget.initialStressLevel;
      _selectedDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  bool get _hasSymptom =>
      !_symptoms.contains('Tidak ada') && _symptoms.isNotEmpty;

  void _toggleSymptom(String item) {
    setState(() {
      if (item == 'Tidak ada') {
        _symptoms
          ..clear()
          ..add('Tidak ada');
      } else {
        _symptoms.remove('Tidak ada');
        if (_symptoms.contains(item)) {
          _symptoms.remove(item);
          if (_symptoms.isEmpty) _symptoms.add('Tidak ada');
        } else {
          _symptoms.add(item);
        }
      }
    });
  }

  Future<void> _pickDate() async {
    if (widget.existingLog != null) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _changeStressDialog() async {
    final chosen = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: PekaColors.krim,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Ubah tingkat stres',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Row(
              children: List.generate(5, (i) {
                final lvl = i + 1;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context, lvl),
                    child: Column(
                      children: [
                        StressFace(level: lvl, size: 42),
                        const SizedBox(height: 6),
                        Text(
                          '$lvl\n${StressInfo.label(lvl)}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (chosen != null) {
      setState(() => _stressLevel = chosen);
    }
  }

  Future<void> _openCamera() async {
    final file = await Navigator.push<XFile?>(
      context,
      MaterialPageRoute(builder: (_) => const CameraCaptureScreen()),
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _pickedPhoto = file;
      _pickedPhotoBytes = bytes;
      _removeExistingPhoto = false;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      setState(() {
        _pickedPhoto = file;
        _pickedPhotoBytes = bytes;
        _removeExistingPhoto = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal mengambil foto: $e')));
    }
  }

  Future<void> _saveNote() async {
    setState(() => _isSaving = true);
    try {
      await ApiService.saveLog(
        uuid: widget.existingLog?.uuid,
        logDate: DateFormat('yyyy-MM-dd').format(_selectedDate),
        stressLevel: _stressLevel,
        ateBreakfast: _ateBreakfast,
        ateLunch: _ateLunch,
        ateDinner: _ateDinner,
        symptoms: _symptoms.toList(),
        symptomSeverity: _hasSymptom ? _severity : 0,
        triggers: _triggers.toList(),
        note: _noteCtrl.text,
        photoFile: _pickedPhoto,
        removePhoto: _removeExistingPhoto,
      );
      if (!mounted) return;
      if (Navigator.canPop(context)) {
        Navigator.pop(context, true);
      } else {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateText = DateFormat('d MMM yyyy', 'id_ID').format(_selectedDate);

    return Scaffold(
      backgroundColor: PekaColors.krim,
      appBar: AppBar(
        title: Text(
          widget.existingLog == null ? 'Catat hari ini' : 'Ubah catatan',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        child: Column(
          children: [
            _FormCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: _pickDate,
                          child: Row(
                            children: [
                              const Text(
                                'stres hari ini  •  ',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: PekaColors.cokelatTeks,
                                ),
                              ),
                              Text(
                                dateText,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: PekaColors.merahMudaTeks,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$_stressLevel - ${StressInfo.label(_stressLevel)}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: PekaColors.cokelat,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _changeStressDialog,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: PekaColors.cokelat,
                      side: const BorderSide(color: PekaColors.cokelat),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                    ),
                    icon: const Text('ubah', style: TextStyle(fontSize: 12)),
                    label: const Icon(Icons.edit_outlined, size: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _FormCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sudah makan hari ini?',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Ketuk yang sudah kamu makan',
                    style: TextStyle(
                      fontSize: 12,
                      color: PekaColors.cokelatTeks,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _ChoicePill(
                        label: 'Sarapan',
                        selected: _ateBreakfast,
                        onTap: () =>
                            setState(() => _ateBreakfast = !_ateBreakfast),
                      ),
                      _ChoicePill(
                        label: 'Makan siang',
                        selected: _ateLunch,
                        onTap: () => setState(() => _ateLunch = !_ateLunch),
                      ),
                      _ChoicePill(
                        label: 'Makan malam',
                        selected: _ateDinner,
                        onTap: () => setState(() => _ateDinner = !_ateDinner),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _FormCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Keluhan lambung',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Pilih satu atau lebih, atau Tidak ada',
                    style: TextStyle(
                      fontSize: 12,
                      color: PekaColors.cokelatTeks,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _symptomOptions.map((item) {
                      final selected = _symptoms.contains(item.$1);
                      return _ChoicePill(
                        label: item.$1,
                        icon: item.$2,
                        selected: selected,
                        onTap: () => _toggleSymptom(item.$1),
                      );
                    }).toList(),
                  ),
                  if (_hasSymptom) ...[
                    const SizedBox(height: 14),
                    const Text(
                      'Tingkat keluhan',
                      style: TextStyle(
                        fontSize: 12,
                        color: PekaColors.cokelatTeks,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: _severityOptions.map((sev) {
                        final selected = _severity == sev.$1;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => setState(() => _severity = sev.$1),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? PekaColors.cokelat
                                      : PekaColors.krim,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: selected
                                        ? PekaColors.cokelat
                                        : PekaColors.garis,
                                  ),
                                ),
                                child: Text(
                                  sev.$2,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: selected
                                        ? PekaColors.krim
                                        : PekaColors.cokelat,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            _FormCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text(
                        'Pemicu stres',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 6),
                      Text(
                        '(opsional)',
                        style: TextStyle(
                          fontSize: 12,
                          color: PekaColors.cokelatTeks,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _triggerOptions.map((tr) {
                      final selected = _triggers.contains(tr);
                      return _ChoicePill(
                        label: tr,
                        selected: selected,
                        onTap: () => setState(() {
                          selected ? _triggers.remove(tr) : _triggers.add(tr);
                        }),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _FormCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text(
                        'Catatan',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 6),
                      Text(
                        '(opsional)',
                        style: TextStyle(
                          fontSize: 12,
                          color: PekaColors.cokelatTeks,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ceritakan harimu',
                    style: TextStyle(
                      fontSize: 12,
                      color: PekaColors.cokelatTeks,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _noteCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Tulis apa saja yang kamu rasakan...',
                      filled: true,
                      fillColor: PekaColors.krim,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: PekaColors.garis),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _FormCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text(
                        'Foto',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 6),
                      Text(
                        '(opsional)',
                        style: TextStyle(
                          fontSize: 12,
                          color: PekaColors.cokelatTeks,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _openCamera,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: PekaColors.krim,
                            foregroundColor: PekaColors.cokelat,
                            side: const BorderSide(color: PekaColors.garis),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.camera_alt_outlined, size: 16),
                          label: const Text(
                            'Ambil foto',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickImage(ImageSource.gallery),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: PekaColors.krim,
                            foregroundColor: PekaColors.cokelat,
                            side: const BorderSide(color: PekaColors.garis),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.photo_outlined, size: 16),
                          label: const Text(
                            'Pilih dari galeri',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_pickedPhotoBytes != null ||
                      (!_removeExistingPhoto &&
                          widget.existingLog?.photoUrl != null &&
                          widget.existingLog!.photoUrl!.isNotEmpty)) ...[
                    const SizedBox(height: 12),
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: _pickedPhotoBytes != null
                              ? Image.memory(
                                  _pickedPhotoBytes!,
                                  width: double.infinity,
                                  height: 170,
                                  fit: BoxFit.cover,
                                )
                              : Image.network(
                                  widget.existingLog!.photoUrl!,
                                  width: double.infinity,
                                  height: 170,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.black54,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 16,
                              ),
                              onPressed: () {
                                setState(() {
                                  _pickedPhoto = null;
                                  _pickedPhotoBytes = null;
                                  _removeExistingPhoto = true;
                                });
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _isSaving ? null : _saveNote,
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      widget.existingLog == null
                          ? 'Simpan catatan'
                          : 'Simpan perubahan',
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  final Widget child;
  const _FormCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PekaColors.beige,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

class _ChoicePill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _ChoicePill({
    required this.label,
    this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? PekaColors.cokelat : PekaColors.krim,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? PekaColors.cokelat : PekaColors.garis,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected ? PekaColors.krim : PekaColors.cokelatTeks,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: selected ? PekaColors.krim : PekaColors.cokelat,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
