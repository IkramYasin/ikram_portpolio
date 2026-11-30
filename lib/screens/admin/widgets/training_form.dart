import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/screens/admin/widgets/training_dialog.dart';

class TrainingForm extends StatefulWidget {
  final List<Training> training;
  final ValueChanged<List<Training>> onChanged;

  const TrainingForm({super.key, required this.training, required this.onChanged});

  @override
  State<TrainingForm> createState() => _TrainingFormState();
}

class _TrainingFormState extends State<TrainingForm> {
  void _addTraining() async {
    final newTraining = await showDialog<Training>(
      context: context,
      builder: (context) => const TrainingDialog(),
    );
    if (newTraining != null) {
      final updatedTraining = [...widget.training, newTraining];
      widget.onChanged(updatedTraining);
    }
  }

  void _editTraining(int index) async {
    final updatedTraining = await showDialog<Training>(
      context: context,
      builder: (context) => TrainingDialog(training: widget.training[index]),
    );
    if (updatedTraining != null) {
      final updatedTrainings = [...widget.training];
      updatedTrainings[index] = updatedTraining;
      widget.onChanged(updatedTrainings);
    }
  }

  void _removeTraining(int index) {
    final updatedTrainings = [...widget.training];
    updatedTrainings.removeAt(index);
    widget.onChanged(updatedTrainings);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListView.builder(
          shrinkWrap: true,
          itemCount: widget.training.length,
          itemBuilder: (context, index) {
            final trainingItem = widget.training[index];
            return ListTile(
              title: Text(trainingItem.name),
              subtitle: Text(trainingItem.institution),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _editTraining(index),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _removeTraining(index),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _addTraining,
          child: const Text('Add Training'),
        ),
      ],
    );
  }
}