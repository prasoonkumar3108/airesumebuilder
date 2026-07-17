import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/models/resume_model.dart';
import '../providers/resume_provider.dart';
import '../../../../core/widgets/custom_text_field.dart';

class AdditionalInfoStep extends ConsumerStatefulWidget {
  const AdditionalInfoStep({super.key});

  @override
  ConsumerState<AdditionalInfoStep> createState() => _AdditionalInfoStepState();
}

class _AdditionalInfoStepState extends ConsumerState<AdditionalInfoStep> {
  // Toggle sections
  bool _showCerts = true;
  bool _showAchievements = false;
  bool _showReferences = false;

  // Certificate controllers
  final _certNameController = TextEditingController();
  final _certIssuerController = TextEditingController();
  final _certDateController = TextEditingController();
  final _certUrlController = TextEditingController();

  // Achievement controllers
  final _achTitleController = TextEditingController();
  final _achDateController = TextEditingController();
  final _achDescController = TextEditingController();

  // Reference controllers
  final _refNameController = TextEditingController();
  final _refRelController = TextEditingController();
  final _refCompanyController = TextEditingController();
  final _refEmailController = TextEditingController();
  final _refPhoneController = TextEditingController();

  void _addCertificate(Resume activeResume) {
    final name = _certNameController.text.trim();
    final issuer = _certIssuerController.text.trim();
    if (name.isEmpty || issuer.isEmpty) return;

    final updated = List<Certificate>.from(activeResume.certificates)
      ..add(Certificate(
        id: const Uuid().v4(),
        name: name,
        issuer: issuer,
        issueDate: _certDateController.text,
        credentialUrl: _certUrlController.text.isNotEmpty ? _certUrlController.text : null,
      ));

    ref.read(activeResumeProvider.notifier).updateCertificates(updated);
    _certNameController.clear();
    _certIssuerController.clear();
    _certDateController.clear();
    _certUrlController.clear();
  }

  void _addAchievement(Resume activeResume) {
    final title = _achTitleController.text.trim();
    if (title.isEmpty) return;

    final updated = List<Achievement>.from(activeResume.achievements)
      ..add(Achievement(
        id: const Uuid().v4(),
        title: title,
        date: _achDateController.text,
        description: _achDescController.text,
      ));

    ref.read(activeResumeProvider.notifier).updateAchievements(updated);
    _achTitleController.clear();
    _achDateController.clear();
    _achDescController.clear();
  }

  void _addReference(Resume activeResume) {
    final name = _refNameController.text.trim();
    if (name.isEmpty) return;

    final updated = List<Reference>.from(activeResume.references)
      ..add(Reference(
        id: const Uuid().v4(),
        name: name,
        relationship: _refRelController.text,
        company: _refCompanyController.text,
        email: _refEmailController.text,
        phone: _refPhoneController.text,
      ));

    ref.read(activeResumeProvider.notifier).updateReferences(updated);
    _refNameController.clear();
    _refRelController.clear();
    _refCompanyController.clear();
    _refEmailController.clear();
    _refPhoneController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final activeResume = ref.watch(activeResumeProvider);
    if (activeResume == null) return const SizedBox();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // 1. Certificates Accordion
          ExpansionPanelList(
            elevation: 1,
            expandedHeaderPadding: EdgeInsets.zero,
            expansionCallback: (index, isExpanded) {
              setState(() {
                if (index == 0) _showCerts = isExpanded;
                if (index == 1) _showAchievements = isExpanded;
                if (index == 2) _showReferences = isExpanded;
              });
            },
            children: [
              // Certificates
              ExpansionPanel(
                isExpanded: _showCerts,
                headerBuilder: (context, isOpen) => ListTile(
                  leading: const Icon(Icons.verified_outlined, color: Colors.blue),
                  title: Text('Certificates (${activeResume.certificates.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                body: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomTextField(label: 'Certificate Name', hint: 'AWS Certified Solutions Architect', controller: _certNameController),
                      const SizedBox(height: 8),
                      CustomTextField(label: 'Issuer', hint: 'Amazon Web Services', controller: _certIssuerController),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: CustomTextField(label: 'Issue Date', hint: 'Aug 2023', controller: _certDateController)),
                          const SizedBox(width: 16),
                          Expanded(child: CustomTextField(label: 'Credential URL', hint: 'https://...', controller: _certUrlController)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          onPressed: () => _addCertificate(activeResume),
                          icon: const Icon(Icons.add),
                          label: const Text('Add Certificate'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: activeResume.certificates.length,
                        itemBuilder: (context, index) {
                          final cert = activeResume.certificates[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(cert.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('${cert.issuer} • ${cert.issueDate}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                final updated = List<Certificate>.from(activeResume.certificates)..removeAt(index);
                                ref.read(activeResumeProvider.notifier).updateCertificates(updated);
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // Achievements
              ExpansionPanel(
                isExpanded: _showAchievements,
                headerBuilder: (context, isOpen) => ListTile(
                  leading: const Icon(Icons.emoji_events_outlined, color: Colors.amber),
                  title: Text('Achievements (${activeResume.achievements.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                body: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomTextField(label: 'Achievement Title', hint: '1st Place Hackathon', controller: _achTitleController),
                      const SizedBox(height: 8),
                      CustomTextField(label: 'Date Received', hint: 'May 2022', controller: _achDateController),
                      const SizedBox(height: 8),
                      CustomTextField(label: 'Description', hint: 'Built a Flutter application that helps local businesses manage stock.', controller: _achDescController, isMultiline: true),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          onPressed: () => _addAchievement(activeResume),
                          icon: const Icon(Icons.add),
                          label: const Text('Add Achievement'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: activeResume.achievements.length,
                        itemBuilder: (context, index) {
                          final ach = activeResume.achievements[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(ach.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('${ach.date} • ${ach.description}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                final updated = List<Achievement>.from(activeResume.achievements)..removeAt(index);
                                ref.read(activeResumeProvider.notifier).updateAchievements(updated);
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // References
              ExpansionPanel(
                isExpanded: _showReferences,
                headerBuilder: (context, isOpen) => ListTile(
                  leading: const Icon(Icons.people_outline, color: Colors.teal),
                  title: Text('References (${activeResume.references.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                body: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomTextField(label: 'Reference Name', hint: 'Jane Smith', controller: _refNameController),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: CustomTextField(label: 'Relationship', hint: 'Former Manager', controller: _refRelController)),
                          const SizedBox(width: 16),
                          Expanded(child: CustomTextField(label: 'Company', hint: 'Acme Corp', controller: _refCompanyController)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: CustomTextField(label: 'Email', hint: 'jane.smith@acme.com', controller: _refEmailController, keyboardType: TextInputType.emailAddress)),
                          const SizedBox(width: 16),
                          Expanded(child: CustomTextField(label: 'Phone', hint: '+1 987 654 3210', controller: _refPhoneController, keyboardType: TextInputType.phone)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          onPressed: () => _addReference(activeResume),
                          icon: const Icon(Icons.add),
                          label: const Text('Add Reference'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: activeResume.references.length,
                        itemBuilder: (context, index) {
                          final refItem = activeResume.references[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(refItem.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('${refItem.relationship} at ${refItem.company} • ${refItem.email}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                final updated = List<Reference>.from(activeResume.references)..removeAt(index);
                                ref.read(activeResumeProvider.notifier).updateReferences(updated);
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
