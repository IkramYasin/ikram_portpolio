import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/portfolio_data.dart';
import '../services/contact_service.dart';
import '../services/portfolio_store.dart';
import '../theme/app_theme.dart';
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
          subtitle: 'Use the contact form or reach out through the direct channels below.',
        );

        return SectionBlock(
          bottom: 96,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading,
              const SizedBox(height: 30),
              if (!mobile)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(flex: 55, child: _ContactForm()),
                    const SizedBox(width: 28),
                    Expanded(
                      flex: 45,
                      child: _ContactInfo(contactInfo: contactInfo),
                    ),
                  ],
                )
              else ...[
                const _ContactForm(),
                const SizedBox(height: 28),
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
  const _ContactForm();

  @override
  Widget build(BuildContext context) {
    final mobile = R.isMobile(context);
    return Panel(
      padding: EdgeInsets.all(mobile ? 18 : 22),
      // Tighter spacing keeps the submit action visible at common desktop heights.
      child: const _ContactFormBody(),
    );
  }
}

class _ContactFormBody extends StatefulWidget {
  const _ContactFormBody();

  @override
  State<_ContactFormBody> createState() => _ContactFormBodyState();
}

class _ContactFormBodyState extends State<_ContactFormBody> {
  static final _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  final _contactService = const ContactService();

  bool _isSubmitting = false;
  bool _sentSuccess = false;
  String? _submitError;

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

    setState(() {
      _isSubmitting = true;
      _submitError = null;
      _sentSuccess = false;
    });

    try {
      await _contactService.submitMessage(
        name: _nameController.text,
        email: _emailController.text,
        subject: _subjectController.text,
        message: _messageController.text,
      );
      if (!mounted) return;
      _nameController.clear();
      _emailController.clear();
      _subjectController.clear();
      _messageController.clear();
      setState(() {
        _sentSuccess = true;
      });
    } on ContactException catch (e) {
      if (!mounted) return;
      setState(() {
        _submitError = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitError =
            'Unable to send your message right now. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_submitError != null) ...[
            ErrorBanner(
              message: _submitError!,
              onDismiss: () => setState(() => _submitError = null),
            ),
            const SizedBox(height: 12),
          ],
          if (_sentSuccess) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.green.o(.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.green.o(.35)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 18,
                    color: AppColors.green,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your message has been sent successfully.',
                      style: AppText.body(
                        size: 13,
                        color: const Color(0xFFBBF7D0),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          TextFormField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              hintText: 'Your full name',
            ),
            validator: (value) {
              if (value == null || value.trim().length < 2) {
                return 'Please enter at least 2 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              hintText: 'you@domain.com',
            ),
            validator: (value) {
              final v = value?.trim() ?? '';
              if (!_emailRegex.hasMatch(v)) {
                return 'Please enter a valid email address';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _subjectController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Subject (optional)',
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
            maxLines: 4,
            validator: (value) {
              if (value == null || value.trim().length < 5) {
                return 'Please enter at least 5 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.send, size: 17),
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
    final location = (contactInfo.location ?? '').trim();
    final availability = (contactInfo.availability ?? '').trim();
    final links = <Widget>[
      if (contactInfo.email.trim().isNotEmpty)
        _ContactLink(
          icon: Icons.email_outlined,
          label: 'EMAIL',
          value: contactInfo.email,
          onTap: () => openUrl('mailto:${contactInfo.email.trim()}'),
        ),
      if ((contactInfo.phone ?? '').trim().isNotEmpty)
        _ContactLink(
          icon: Icons.phone_outlined,
          label: 'PHONE',
          value: contactInfo.phone!.trim(),
        ),
      if (contactInfo.githubUrl.trim().isNotEmpty)
        _ContactLink(
          icon: Icons.code,
          label: 'GITHUB',
          value: contactInfo.githubUrl
              .replaceFirst('https://', '')
              .replaceFirst('http://', ''),
          onTap: () => openUrl(contactInfo.githubUrl),
        ),
      if (contactInfo.linkedinUrl.trim().isNotEmpty)
        _ContactLink(
          icon: Icons.link,
          label: 'LINKEDIN',
          value: contactInfo.linkedinUrl
              .replaceFirst('https://', '')
              .replaceFirst('http://', ''),
          onTap: () => openUrl(contactInfo.linkedinUrl),
        ),
      if (location.isNotEmpty || availability.isNotEmpty)
        _ContactLink(
          icon: Icons.location_on_outlined,
          label: location.isNotEmpty && availability.isNotEmpty
              ? 'LOCATION / AVAILABILITY'
              : location.isNotEmpty
              ? 'LOCATION'
              : 'AVAILABILITY',
          value: [
            location,
            availability,
          ].where((value) => value.isNotEmpty).join(' · '),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Direct Channels',
          style: AppText.display(size: 17, weight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        if (links.isEmpty)
          const EmptyStateCard(
            icon: Icons.contact_mail_outlined,
            title: 'No direct links configured',
            subtitle: 'Use the contact form to send a message.',
          )
        else
          for (var i = 0; i < links.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == links.length - 1 ? 0 : 14),
              child: links[i],
            ),
      ],
    );
  }
}

class _ContactLink extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _ContactLink({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Panel(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: AppColors.cyan.o(.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: AppColors.cyan),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppText.mono(size: 10, color: AppColors.muted),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: AppText.body(size: 13, color: AppColors.text),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (onTap != null)
            const Icon(Icons.north_east, size: 14, color: AppColors.cyan),
        ],
      ),
    );

    if (onTap == null) return content;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: content,
      ),
    );
  }
}
