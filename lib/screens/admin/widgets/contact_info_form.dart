import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/theme/app_theme.dart';
import 'package:ikram_portpolio/widgets/common.dart';

class ContactInfoForm extends StatefulWidget {
  final ContactInfo contactInfo;
  final ValueChanged<ContactInfo> onChanged;

  const ContactInfoForm({
    super.key,
    required this.contactInfo,
    required this.onChanged,
  });

  @override
  State<ContactInfoForm> createState() => _ContactInfoFormState();
}

class _ContactInfoFormState extends State<ContactInfoForm> {
  late final TextEditingController _emailCtrl;
  late final TextEditingController _githubCtrl;
  late final TextEditingController _linkedinCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _availabilityCtrl;
  late final TextEditingController _cvCtrl;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: widget.contactInfo.email);
    _githubCtrl = TextEditingController(text: widget.contactInfo.githubUrl);
    _linkedinCtrl = TextEditingController(text: widget.contactInfo.linkedinUrl);
    _phoneCtrl = TextEditingController(text: widget.contactInfo.phone ?? '');
    _locationCtrl =
        TextEditingController(text: widget.contactInfo.location ?? '');
    _availabilityCtrl =
        TextEditingController(text: widget.contactInfo.availability ?? '');
    _cvCtrl = TextEditingController(text: widget.contactInfo.cvUrl ?? '');
  }

  @override
  void didUpdateWidget(covariant ContactInfoForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync(_emailCtrl, widget.contactInfo.email);
    _sync(_githubCtrl, widget.contactInfo.githubUrl);
    _sync(_linkedinCtrl, widget.contactInfo.linkedinUrl);
    _sync(_phoneCtrl, widget.contactInfo.phone ?? '');
    _sync(_locationCtrl, widget.contactInfo.location ?? '');
    _sync(_availabilityCtrl, widget.contactInfo.availability ?? '');
    _sync(_cvCtrl, widget.contactInfo.cvUrl ?? '');
  }

  void _sync(TextEditingController ctrl, String value) {
    if (ctrl.text != value) ctrl.text = value;
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _githubCtrl.dispose();
    _linkedinCtrl.dispose();
    _phoneCtrl.dispose();
    _locationCtrl.dispose();
    _availabilityCtrl.dispose();
    _cvCtrl.dispose();
    super.dispose();
  }

  void _emit() {
    final phone = _phoneCtrl.text.trim();
    final location = _locationCtrl.text.trim();
    final availability = _availabilityCtrl.text.trim();
    final cv = _cvCtrl.text.trim();
    widget.onChanged(
      ContactInfo(
        email: _emailCtrl.text.trim(),
        githubUrl: _githubCtrl.text.trim(),
        linkedinUrl: _linkedinCtrl.text.trim(),
        phone: phone.isEmpty ? null : phone,
        location: location.isEmpty ? null : location,
        availability: availability.isEmpty ? null : availability,
        cvUrl: cv.isEmpty ? null : cv,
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
                'Contact & External Links',
                style: AppText.display(size: 18, weight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Used in the Hero section, Contact tab, and site footer.',
                style: AppText.body(size: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'you@domain.com',
                  prefixIcon: Icon(Icons.email_outlined, size: 18),
                ),
                onChanged: (_) => _emit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _githubCtrl,
                decoration: const InputDecoration(
                  labelText: 'GitHub Profile URL',
                  hintText: 'https://github.com/username',
                  prefixIcon: Icon(Icons.code, size: 18),
                ),
                onChanged: (_) => _emit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _linkedinCtrl,
                decoration: const InputDecoration(
                  labelText: 'LinkedIn Profile URL',
                  hintText: 'https://linkedin.com/in/username',
                  prefixIcon: Icon(Icons.link, size: 18),
                ),
                onChanged: (_) => _emit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneCtrl,
                decoration: const InputDecoration(
                  labelText: 'Phone Number (optional)',
                  hintText: '+92 ...',
                  prefixIcon: Icon(Icons.phone_outlined, size: 18),
                ),
                onChanged: (_) => _emit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationCtrl,
                decoration: const InputDecoration(
                  labelText: 'Location (optional)',
                  hintText: 'City, region, country',
                  prefixIcon: Icon(Icons.location_on_outlined, size: 18),
                ),
                onChanged: (_) => _emit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _availabilityCtrl,
                decoration: const InputDecoration(
                  labelText: 'Availability (optional)',
                  hintText: 'Current availability',
                  prefixIcon: Icon(Icons.work_outline, size: 18),
                ),
                onChanged: (_) => _emit(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _cvCtrl,
                decoration: const InputDecoration(
                  labelText: 'CV / Resume PDF URL (optional)',
                  hintText: 'https://...',
                  prefixIcon: Icon(Icons.description_outlined, size: 18),
                ),
                onChanged: (_) => _emit(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
