import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/theme/app_theme.dart';
import 'package:ikram_portpolio/widgets/common.dart';

class AboutForm extends StatefulWidget {
  final About about;
  final ValueChanged<About> onChanged;

  const AboutForm({super.key, required this.about, required this.onChanged});

  @override
  State<AboutForm> createState() => _AboutFormState();
}

class _AboutFormState extends State<AboutForm> {
  late final TextEditingController _nameController;
  late final TextEditingController _professionController;
  late final TextEditingController _summaryController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.about.name);
    _professionController =
        TextEditingController(text: widget.about.profession);
    _summaryController = TextEditingController(text: widget.about.summary);
  }

  @override
  void didUpdateWidget(covariant AboutForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.about.name != widget.about.name &&
        _nameController.text != widget.about.name) {
      _nameController.text = widget.about.name;
    }
    if (oldWidget.about.profession != widget.about.profession &&
        _professionController.text != widget.about.profession) {
      _professionController.text = widget.about.profession;
    }
    if (oldWidget.about.summary != widget.about.summary &&
        _summaryController.text != widget.about.summary) {
      _summaryController.text = widget.about.summary;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _professionController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  void _emit() {
    widget.onChanged(
      About(
        name: _nameController.text,
        profession: _professionController.text,
        summary: _summaryController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: Panel(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Profile & Bio',
                style: AppText.display(size: 18, weight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Controls the hero greeting and the About Me section.',
                style: AppText.body(size: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'Ikram Yasin',
                ),
                onChanged: (_) => _emit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _professionController,
                decoration: const InputDecoration(
                  labelText: 'Role / Headline',
                  hintText: 'Flutter & Python Developer',
                ),
                onChanged: (_) => _emit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _summaryController,
                decoration: const InputDecoration(
                  labelText: 'Biography Summary',
                  alignLabelWithHint: true,
                ),
                maxLines: 6,
                onChanged: (_) => _emit(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
