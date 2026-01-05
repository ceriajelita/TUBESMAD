import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/advice_response.dart';

class AdviceScreen extends StatefulWidget {
  const AdviceScreen({super.key});

  @override
  State<AdviceScreen> createState() => _AdviceScreenState();
}

class _AdviceScreenState extends State<AdviceScreen> {
  final _apiService = ApiService();
  AdviceResponse? _adviceResponse;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAdvice();
  }

  Future<void> _loadAdvice() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _apiService.getHealthAdvice();
      setState(() {
        _adviceResponse = response;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saran Kesehatan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAdvice,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadAdvice,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _adviceResponse == null ||
                    (_adviceResponse!.data == null &&
                        (_adviceResponse!.advice == null ||
                            _adviceResponse!.advice!.isEmpty))
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.info_outline,
                            size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          _adviceResponse?.message ??
                              'Belum ada data kesehatan',
                          style: const TextStyle(
                              fontSize: 16, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_adviceResponse!.data?.latestRecord != null) ...[
                          const Text(
                            'Data Terakhir',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_adviceResponse!
                                          .data!.latestRecord!.bloodPressureSystolic !=
                                      null)
                                    _buildInfoRow(
                                      'Tekanan Darah',
                                      '${_adviceResponse!.data!.latestRecord!.bloodPressureSystolic}/${_adviceResponse!.data!.latestRecord!.bloodPressureDiastolic} mmHg',
                                    ),
                                  if (_adviceResponse!
                                          .data!.latestRecord!.bloodSugar !=
                                      null)
                                    _buildInfoRow(
                                      'Gula Darah',
                                      '${_adviceResponse!.data!.latestRecord!.bloodSugar} mg/dL',
                                    ),
                                  if (_adviceResponse!
                                          .data!.latestRecord!.weight !=
                                      null)
                                    _buildInfoRow(
                                      'Berat Badan',
                                      '${_adviceResponse!.data!.latestRecord!.weight} kg',
                                    ),
                                  if (_adviceResponse!
                                          .data!.latestRecord!.mood !=
                                      null)
                                    _buildInfoRow(
                                      'Mood',
                                      _adviceResponse!.data!.latestRecord!.mood!,
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                        const Text(
                          'Saran Kesehatan',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...(_adviceResponse!.data?.advice ?? _adviceResponse!.advice ?? [])
                            .map((advice) => _buildAdviceCard(advice))
                            .toList(),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Widget _buildAdviceCard(HealthAdvice advice) {
    Color cardColor;
    IconData iconData;

    switch (advice.level) {
      case 'high':
      case 'warning':
        cardColor = Colors.red.shade50;
        iconData = Icons.warning;
        break;
      case 'low':
        cardColor = Colors.orange.shade50;
        iconData = Icons.info;
        break;
      case 'pre_high':
        cardColor = Colors.yellow.shade50;
        iconData = Icons.info_outline;
        break;
      case 'positive':
      case 'normal':
        cardColor = Colors.green.shade50;
        iconData = Icons.check_circle;
        break;
      default:
        cardColor = Colors.blue.shade50;
        iconData = Icons.info;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(iconData, color: _getLevelColor(advice.level)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getTypeLabel(advice.type),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              advice.message,
              style: const TextStyle(fontSize: 16),
            ),
            if (advice.recommendations.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Rekomendasi:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ...advice.recommendations.map((rec) => Padding(
                    padding: const EdgeInsets.only(left: 16, bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(fontSize: 16)),
                        Expanded(
                          child: Text(rec),
                        ),
                      ],
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }

  Color _getLevelColor(String level) {
    switch (level) {
      case 'high':
      case 'warning':
        return Colors.red;
      case 'low':
        return Colors.orange;
      case 'pre_high':
        return Colors.yellow.shade700;
      case 'positive':
      case 'normal':
        return Colors.green;
      default:
        return Colors.blue;
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'blood_pressure':
        return 'Tekanan Darah';
      case 'blood_sugar':
        return 'Gula Darah';
      case 'weight':
        return 'Berat Badan';
      case 'mood':
        return 'Mood';
      default:
        return type;
    }
  }
}



