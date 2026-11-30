import 'package:flutter/material.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/screens/admin/widgets/certificate_dialog.dart';

class CertificatesForm extends StatefulWidget {
  final List<Certificate> certificates;
  final ValueChanged<List<Certificate>> onChanged;

  const CertificatesForm({super.key, required this.certificates, required this.onChanged});

  @override
  State<CertificatesForm> createState() => _CertificatesFormState();
}

class _CertificatesFormState extends State<CertificatesForm> {
  void _addCertificate() async {
    final newCertificate = await showDialog<Certificate>(
      context: context,
      builder: (context) => const CertificateDialog(),
    );
    if (newCertificate != null) {
      final updatedCertificates = [...widget.certificates, newCertificate];
      widget.onChanged(updatedCertificates);
    }
  }

  void _editCertificate(int index) async {
    final updatedCertificate = await showDialog<Certificate>(
      context: context,
      builder: (context) => CertificateDialog(certificate: widget.certificates[index]),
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
    return Column(
      children: [
        ListView.builder(
          shrinkWrap: true,
          itemCount: widget.certificates.length,
          itemBuilder: (context, index) {
            final certificate = widget.certificates[index];
            return ListTile(
              title: Text(certificate.name),
              subtitle: Text(certificate.institution),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _editCertificate(index),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _removeCertificate(index),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _addCertificate,
          child: const Text('Add Certificate'),
        ),
      ],
    );
  }
}