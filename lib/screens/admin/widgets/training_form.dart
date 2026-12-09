import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/screens/admin/widgets/training_dialog.dart';
import 'package:ikram_portpolio/theme/app_theme.dart';
import 'package:ikram_portpolio/widgets/common.dart';

class TrainingForm extends StatefulWidget {
  final List<Training> training;
  final ValueChanged<List<Training>> onChanged;

  const TrainingForm({
    super.key,
    required this.training,
    required this.onChanged,
  });

  @override
  State<TrainingForm> createState() => _TrainingFormState();
}

class _TrainingFormState extends State<TrainingForm> {
  Future<void> _addTraining() async {
    final newTraining = await showDialog<Training>(
      context: context,
      builder: (context) => const TrainingDialog(),
    );
    if (newTraining != null) {
      widget.onChanged([...widget.training, newTraining]);
    }
  }

  Future<void> _editTraining(int index) async {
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
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Education & Training (${widget.training.length})',
                style: AppText.display(size: 17, weight: FontWeight.w700),
              ),
              ElevatedButton.icon(
                onPressed: _addTraining,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Entry'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: widget.training.isEmpty
                ? EmptyStateCard(
                    icon: Icons.school_outlined,
                    title: 'No education or training entries',
                    subtitle:
                        'Add university degrees, bootcamps, or technical courses.',
                    actionLabel: 'Add First Entry',
                    onAction: _addTraining,
                  )
                : ListView.separated(
                    itemCount: widget.training.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = widget.training[index];
                      return Panel(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: AppText.body(
                                      size: 14,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.institution,
                                    style: AppText.body(
                                      size: 12.5,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                  if ((item.year ?? '').trim().isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    TagChip(item.year!.trim()),
                                  ],
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Edit entry',
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              onPressed: () => _editTraining(index),
                            ),
                            IconButton(
                              tooltip: 'Remove entry',
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: AppColors.danger,
                              ),
                              onPressed: () => _removeTraining(index),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
