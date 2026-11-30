import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../services/portfolio_store.dart';
import '../models/portfolio_data.dart';
import 'common.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PortfolioStore>(
      builder: (context, store, child) {
        final contactInfo = store.portfolioData.contactInfo;
        final mobile = R.isMobile(context);

        const heading = SectionHeading(
          label: '06 / CONTACT',
          title: "Have an idea? Let's",
          accent: 'build it.',
          subtitle:
              "I'm interested in learning opportunities, collaboration and meaningful projects. Feel free to reach out.",
        );

        return SectionBlock(
          bottom: 100,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading,
              const SizedBox(height: 30),
              if (!mobile)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 55, child: _ContactForm()),
                    const SizedBox(width: 30),
                    Expanded(flex: 45, child: _ContactInfo(contactInfo: contactInfo)),
                  ],
                )
              else ...[
                _ContactForm(),
                const SizedBox(height: 30),
                _ContactInfo(contactInfo: contactInfo),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ContactForm extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final mobile = R.isMobile(context);
    return Container(
      padding: EdgeInsets.all(mobile ? 24 : 32),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.cardGradientStart, AppColors.cardGradientEnd],
        ),
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(13),
      ),
      child: _ContactFormBody(),
    );
  }
}

class _ContactFormBody extends StatefulWidget {
  @override
  State<_ContactFormBody> createState() => _ContactFormBodyState();
}

class _ContactFormBodyState extends State<_ContactFormBody> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Message sent successfully!'),
        backgroundColor: AppColors.green,
      ),
    );
    _nameController.clear();
    _emailController.clear();
    _subjectController.clear();
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              hintText: 'Your full name',
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your name';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              hintText: 'you@domain.com',
            ),
            validator: (value) {
              if (value == null || value.isEmpty || !value.contains('@')) {
                return 'Please enter a valid email';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _subjectController,
            decoration: const InputDecoration(
              labelText: 'Subject',
              hintText: 'Project inquiry, internship, or collaboration',
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _messageController,
            decoration: const InputDecoration(
              labelText: 'Message',
              hintText: 'Tell me about your project or opportunity...',
            ),
            maxLines: 5,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a message';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.cyan,
                foregroundColor: const Color(0xFF04111C),
                disabledBackgroundColor: AppColors.cyan.o(.5),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.send, size: 18),
                        SizedBox(width: 8),
                        Text('Send Message'),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactInfo extends StatelessWidget {
  final ContactInfo contactInfo;

  const _ContactInfo({required this.contactInfo});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Get in Touch',
          style: AppText.body(
            size: 16,
            weight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 20),
        if (contactInfo.email.isNotEmpty)
          _ContactLink(
            icon: Icons.email,
            label: 'Email',
            value: contactInfo.email,
            onTap: () => openUrl('mailto:${contactInfo.email}'),
          ),
        if (contactInfo.email.isNotEmpty && (contactInfo.linkedinUrl.isNotEmpty || contactInfo.githubUrl.isNotEmpty))
          const SizedBox(height: 16),
        if (contactInfo.linkedinUrl.isNotEmpty)
          _ContactLink(
            icon: Icons.link,
            label: 'LinkedIn',
            value: contactInfo.linkedinUrl.replaceFirst('https://', '').replaceFirst('http://', ''),
            onTap: () => openUrl(contactInfo.linkedinUrl),
          ),
        if (contactInfo.linkedinUrl.isNotEmpty && contactInfo.githubUrl.isNotEmpty)
          const SizedBox(height: 16),
        if (contactInfo.githubUrl.isNotEmpty)
          _ContactLink(
            icon: Icons.code,
            label: 'GitHub',
            value: contactInfo.githubUrl.replaceFirst('https://', '').replaceFirst('http://', ''),
            onTap: () => openUrl(contactInfo.githubUrl),
          ),
      ],
    );
  }
}

class _ContactLink extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _ContactLink({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.cyan.o(.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: AppColors.cyan),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppText.body(
                        size: 11,
                        color: AppColors.muted,
                        weight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: AppText.body(
                        size: 13,
                        color: AppColors.text,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.north_east,
                size: 14,
                color: AppColors.cyan,
              ),
            ],
          ),
        ),
      ),
    );
  }
}