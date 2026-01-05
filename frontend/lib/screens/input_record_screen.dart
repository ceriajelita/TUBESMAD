import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/health_record.dart';

class InputRecordScreen extends StatefulWidget {
  const InputRecordScreen({super.key});

  @override
  State<InputRecordScreen> createState() => _InputRecordScreenState();
}

class _InputRecordScreenState extends State<InputRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  final _bloodSugarController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _notesController = TextEditingController();
  final _apiService = ApiService();
  
  String? _selectedMood;
  bool _isLoading = false;

  final List<String> _moods = [
    'happy',
    'sad',
    'anxious',
    'calm',
    'stressed',
    'excited',
    'tired',
    'energetic',
  ];

  @override
  void dispose() {
    _systolicController.dispose();
    _diastolicController.dispose();
    _bloodSugarController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveRecord() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final record = HealthRecord(
        id: 0,
        userId: 0,
        bloodPressureSystolic: _systolicController.text.isNotEmpty
            ? int.tryParse(_systolicController.text)
            : null,
        bloodPressureDiastolic: _diastolicController.text.isNotEmpty
            ? int.tryParse(_diastolicController.text)
            : null,
        bloodSugar: _bloodSugarController.text.isNotEmpty
            ? double.tryParse(_bloodSugarController.text)
            : null,
        weight: _weightController.text.isNotEmpty
            ? double.tryParse(_weightController.text)
            : null,
        height: _heightController.text.isNotEmpty
            ? double.tryParse(_heightController.text)
            : null,
        mood: _selectedMood,
        notes: _notesController.text.isNotEmpty
            ? _notesController.text
            : null,
      );

      final response = await _apiService.createHealthRecord(record);

      if (mounted) {
        if (response.isSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data berhasil disimpan')),
          );
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response.message)),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Input Data Kesehatan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Tekanan Darah',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _systolicController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Sistolik',
                        border: OutlineInputBorder(),
                        suffixText: 'mmHg',
                      ),
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          final num = int.tryParse(value);
                          if (num == null || num < 0 || num > 300) {
                            return 'Nilai tidak valid';
                          }
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _diastolicController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Diastolik',
                        border: OutlineInputBorder(),
                        suffixText: 'mmHg',
                      ),
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          final num = int.tryParse(value);
                          if (num == null || num < 0 || num > 200) {
                            return 'Nilai tidak valid';
                          }
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _bloodSugarController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Gula Darah',
                  border: OutlineInputBorder(),
                  suffixText: 'mg/dL',
                  prefixIcon: Icon(Icons.bloodtype),
                ),
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final num = double.tryParse(value);
                    if (num == null || num < 0 || num > 500) {
                      return 'Nilai tidak valid';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _weightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Berat Badan',
                  border: OutlineInputBorder(),
                  suffixText: 'kg',
                  prefixIcon: Icon(Icons.monitor_weight),
                ),
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final num = double.tryParse(value);
                    if (num == null || num < 0 || num > 500) {
                      return 'Nilai tidak valid';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _heightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Tinggi Badan (Opsional)',
                  border: OutlineInputBorder(),
                  suffixText: 'cm',
                  prefixIcon: Icon(Icons.height),
                  helperText: 'Diperlukan untuk menghitung BMI yang akurat',
                ),
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final num = double.tryParse(value);
                    if (num == null || num < 50 || num > 250) {
                      return 'Nilai tidak valid (50-250 cm)';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedMood,
                decoration: const InputDecoration(
                  labelText: 'Mood',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.mood),
                ),
                items: _moods.map((mood) {
                  return DropdownMenuItem(
                    value: mood,
                    child: Text(mood),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedMood = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan (Opsional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveRecord,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Simpan',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



