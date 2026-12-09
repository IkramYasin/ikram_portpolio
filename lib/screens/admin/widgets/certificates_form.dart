import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/screens/admin/widgets/certificate_dialog.dart';
import 'package:ikram_portpolio/theme/app_theme.dart';
import 'package:ikram_portpolio/widgets/common.dart';

class CertificatesForm extends StatefulWidget {
  final List<Certificate> certificates;
  final ValueChanged<List<Certificate>> onChanged;

  const CertificatesForm({
    super.key,
    required this.certificates,
    required this.onChanged,
  });

  @override
  State<CertificatesForm> createState() => _CertificatesFormState();
}

class _CertificatesFormState extends State<CertificatesForm> {
  Future<void> _addCertificate() async {
    final newCertificate = await showDialog<Certificate>(
      context: context,
      builder: (context) => const CertificateDialog(),
    );
    if (newCertificate != null) {
      widget.onChanged([...widget.certificates, newCertificate]);
    }
  }

  Future<void> _editCertificate(int index) async {
    final updatedCertificate = await showDialog<Certificate>(
      context: context,
      builder: (context) =>
          CertificateDialog(certificate: widget.certificates[index]),
    );
    if (updatedCertificate != null) {
      final updatedCertificates = [...widget.certificates];
      updatedCertificates[index] = updatedCertificate;
      widget.onChanged(updatedCertificates);
    }
  }

  void _removeCertificate(int index) {
    final updatedCertificates = [...widget.certificates];
    updatedCertificates.removeAt(index);
    widget.onChanged(updatedCertificates);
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
                'Certificates (${widget.certificates.length})',
                style: AppText.display(size: 17, weight: FontWeight.w700),
              ),
              ElevatedButton.icon(
                onPressed: _addCertificate,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Certificate'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: widget.certificates.isEmpty
                ? EmptyStateCard(
                    icon: Icons.verified_outlined,
                    title: 'No certificates added yet',
                    subtitle:
                        'Add verified credentials from IBM, Google, Coursera, or other platforms.',
                    actionLabel: 'Add First Certificate',
                    onAction: _addCertificate,
                  )
                : ListView.separated(
                    itemCount: widget.certificates.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final certificate = widget.certificates[index];
                      return Panel(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    certificate.name,
                                    style: AppText.body(
                                      size: 14,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    certificate.institution,
                                    style: AppText.body(
                                      size: 12.5,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                  if ((certificate.year ?? '')
                                          .trim()
                                          .isNotEmpty ||
                                      certificate.url.trim().isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        if ((certificate.year ?? '')
                                            .trim()
                                            .isNotEmpty)
                                          TagChip(certificate.year!.trim()),
                                        if (certificate.url.trim().isNotEmpty)
                                          const TagChip('Verification Link'),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Edit certificate',
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              onPressed: () => _editCertificate(index),
                            ),
                            IconButton(
                              tooltip: 'Remove certificate',
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: AppColors.danger,
                              ),
                              onPressed: () => _removeCertificate(index),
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
