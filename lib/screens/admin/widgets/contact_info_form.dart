import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';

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
  late ContactInfo _contactInfo;

  @override
  void initState() {
    super.initState();
    _contactInfo = widget.contactInfo;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contact Information',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFFF5F7FA),
          ),
        ),
        const SizedBox(height: 20),
        _buildTextField(
          label: 'Email Address',
          initialValue: _contactInfo.email,
          hint: 'you@domain.com',
          onChanged: (value) => _update(email: value),
          icon: Icons.email,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'GitHub URL',
          initialValue: _contactInfo.githubUrl,
          hint: 'https://github.com/username',
          onChanged: (value) => _update(githubUrl: value),
          icon: Icons.code,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'LinkedIn URL',
          initialValue: _contactInfo.linkedinUrl,
          hint: 'https://linkedin.com/in/username',
          onChanged: (value) => _update(linkedinUrl: value),
          icon: Icons.link,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Phone (optional)',
          initialValue: _contactInfo.phone ?? '',
          hint: '+1 234 567 890',
          onChanged: (value) => _update(phone: value.isEmpty ? null : value),
          icon: Icons.phone,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'Location (optional)',
          initialValue: _contactInfo.location ?? '',
          hint: 'City, Country',
          onChanged: (value) => _update(location: value.isEmpty ? null : value),
          icon: Icons.location_on,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          label: 'CV URL (optional)',
          initialValue: _contactInfo.cvUrl ?? '',
          hint: 'https://example.com/cv.pdf',
          onChanged: (value) => _update(cvUrl: value.isEmpty ? null : value),
          icon: Icons.description,
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required String initialValue,
    required String hint,
    required IconData icon,
    required ValueChanged<String> onChanged,
  }) {
    return TextFormField(
      initialValue: initialValue,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20, color: const Color(0xFF00D9F5)),
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: const Color(0xFF0F172A),
      ),
      onChanged: onChanged,
    );
  }

  void _update({
    String? email,
    String? githubUrl,
    String? linkedinUrl,
    String? phone,
    String? location,
    String? cvUrl,
  }) {
    setState(() {
      _contactInfo = _contactInfo.copyWith(
        email: email,
        githubUrl: githubUrl,
        linkedinUrl: linkedinUrl,
        phone: phone,
        location: location,
        cvUrl: cvUrl,
      );
    });
    widget.onChanged(_contactInfo);
  }
}