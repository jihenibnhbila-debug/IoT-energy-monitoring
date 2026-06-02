import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/energy_viewmodel.dart';

class EcoModeToggle extends StatelessWidget {
  const EcoModeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<EnergyViewModel>(context);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.eco, color: Colors.green),
                    SizedBox(width: 10),
                    Text(
                      'Mode Éco',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Switch(
                  value: viewModel.isEcoMode,
                  onChanged: (value) => viewModel.toggleEcoMode(value),
                  activeColor: Colors.green,
                ),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Activation Automatique (IA)'),
                Checkbox(
                  value: viewModel.isAutoMode,
                  onChanged: (value) => viewModel.toggleAutoMode(value ?? false),
                ),
              ],
            ),
            if (viewModel.isEcoMode)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(
                  'Le système optimise actuellement votre consommation.',
                  style: TextStyle(color: Colors.green, fontStyle: FontStyle.italic),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
