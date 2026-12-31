import 'package:material_ui/material_ui.dart';

import '../utils/rainwater_calculator.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _areaController = TextEditingController(text: '1000');
  final _rainController = TextEditingController(text: '1');
  final _runoffController = TextEditingController(text: '85');
  final _barrelController = TextEditingController(text: '55');
  bool _metric = false;
  RainwaterEstimate? _estimate;
  String? _error;

  @override
  void dispose() {
    _areaController.dispose();
    _rainController.dispose();
    _runoffController.dispose();
    _barrelController.dispose();
    super.dispose();
  }

  void _calculate() {
    final area = double.tryParse(_areaController.text);
    final rainfall = double.tryParse(_rainController.text);
    final runoff = double.tryParse(_runoffController.text);
    final barrel = double.tryParse(_barrelController.text);

    if (area == null ||
        rainfall == null ||
        runoff == null ||
        barrel == null ||
        area <= 0 ||
        rainfall <= 0 ||
        runoff <= 0 ||
        runoff > 100 ||
        barrel <= 0) {
      setState(() {
        _error = 'Enter valid values: runoff must be 1–100%.';
        _estimate = null;
      });
      return;
    }

    setState(() {
      _error = null;
      _estimate = calculateRainwater(
        roofArea: area,
        rainfall: rainfall,
        runoffCoefficient: runoff / 100,
        barrelCapacity: barrel,
        metric: _metric,
      );
    });
  }

  void _reset() {
    _areaController.text = _metric ? '100' : '1000';
    _rainController.text = _metric ? '25' : '1';
    _runoffController.text = '85';
    _barrelController.text = _metric ? '200' : '55';
    setState(() {
      _estimate = null;
      _error = null;
    });
  }

  void _setMetric(bool metric) {
    if (metric == _metric) return;
    setState(() {
      _metric = metric;
      _areaController.text = metric ? '100' : '1000';
      _rainController.text = metric ? '25' : '1';
      _barrelController.text = metric ? '200' : '55';
      _estimate = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final volumeUnit = _metric ? 'litres' : 'US gallons';
    final areaUnit = _metric ? 'm²' : 'ft²';
    final rainUnit = _metric ? 'mm' : 'in';
    final barrelUnit = _metric ? 'L' : 'gal';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rain barrel calculator'),
        actions: [
          IconButton(
            tooltip: 'Reset',
            onPressed: _reset,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(
              'Estimate how much rain you can collect',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Imperial')),
                ButtonSegment(value: true, label: Text('Metric')),
              ],
              selected: {_metric},
              onSelectionChanged: (values) => _setMetric(values.first),
            ),
            const SizedBox(height: 18),
            _InputCard(
              children: [
                _NumberField(
                  controller: _areaController,
                  label: 'Roof area',
                  suffix: areaUnit,
                  icon: Icons.home_outlined,
                ),
                _NumberField(
                  controller: _rainController,
                  label: 'Rainfall',
                  suffix: rainUnit,
                  icon: Icons.water_drop_outlined,
                ),
                _NumberField(
                  controller: _runoffController,
                  label: 'Runoff efficiency',
                  suffix: '%',
                  icon: Icons.percent,
                ),
                _NumberField(
                  controller: _barrelController,
                  label: 'Barrel capacity',
                  suffix: barrelUnit,
                  icon: Icons.inventory_2_outlined,
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: colors.error)),
            ],
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _calculate,
              icon: const Icon(Icons.calculate_outlined),
              label: const Text('Calculate collection'),
            ),
            if (_estimate != null) ...[
              const SizedBox(height: 24),
              Text(
                'Your estimate',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_formatNumber(_estimate!.collectedVolume)} $volumeUnit',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: colors.onPrimaryContainer,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'potential rainwater collected',
                      style: TextStyle(color: colors.onPrimaryContainer),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _ResultStat(
                            value: '${_estimate!.barrelsNeeded}',
                            label: 'barrels needed',
                          ),
                        ),
                        Expanded(
                          child: _ResultStat(
                            value:
                                '${_estimate!.barrelFillPercent.toStringAsFixed(0)}%',
                            label: 'of one barrel',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatNumber(double value) =>
      value >= 1000 ? value.toStringAsFixed(0) : value.toStringAsFixed(1);
}

class _InputCard extends StatelessWidget {
  const _InputCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: children),
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.suffix,
    required this.icon,
  });

  final TextEditingController controller;
  final String label;
  final String suffix;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  const _ResultStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(label),
      ],
    );
  }
}
