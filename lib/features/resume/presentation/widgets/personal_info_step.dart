import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../domain/models/resume_model.dart';
import '../providers/resume_provider.dart';
import '../../../../core/widgets/custom_text_field.dart';

class PersonalInfoStep extends ConsumerWidget {
  const PersonalInfoStep({super.key});

  Future<void> _pickImage(WidgetRef ref, PersonalInfo info) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) {
      final updated = info.copyWith(photoPath: pickedFile.path);
      ref.read(activeResumeProvider.notifier).updatePersonalInfo(updated);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeResume = ref.watch(activeResumeProvider);
    if (activeResume == null) return const SizedBox();
    
    final info = activeResume.personalInfo;
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Profile Photo Picker
          GestureDetector(
            onTap: () => _pickImage(ref, info),
            child: CircleAvatar(
              radius: 50,
              backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
              backgroundImage: info.photoPath != null && info.photoPath!.isNotEmpty
                  ? FileImage(File(info.photoPath!))
                  : null,
              child: info.photoPath == null || info.photoPath!.isEmpty
                  ? Icon(Icons.add_a_photo, size: 36, color: theme.colorScheme.primary)
                  : null,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap to upload photo',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 24),
          
          CustomTextField(
            label: 'Full Name',
            hint: 'John Doe',
            controller: TextEditingController(text: info.name)
              ..selection = TextSelection.collapsed(offset: info.name.length),
            prefixIcon: Icons.person_outline,
            onChanged: (val) {
              ref.read(activeResumeProvider.notifier).updatePersonalInfo(info.copyWith(name: val));
            },
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'Email Address',
                  hint: 'john.doe@example.com',
                  keyboardType: TextInputType.emailAddress,
                  controller: TextEditingController(text: info.email)
                    ..selection = TextSelection.collapsed(offset: info.email.length),
                  prefixIcon: Icons.email_outlined,
                  onChanged: (val) {
                    ref.read(activeResumeProvider.notifier).updatePersonalInfo(info.copyWith(email: val));
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomTextField(
                  label: 'Phone Number',
                  hint: '+1 123 456 7890',
                  keyboardType: TextInputType.phone,
                  controller: TextEditingController(text: info.phone)
                    ..selection = TextSelection.collapsed(offset: info.phone.length),
                  prefixIcon: Icons.phone_outlined,
                  onChanged: (val) {
                    ref.read(activeResumeProvider.notifier).updatePersonalInfo(info.copyWith(phone: val));
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          CustomTextField(
            label: 'Address / Location',
            hint: 'New York, USA',
            controller: TextEditingController(text: info.address)
              ..selection = TextSelection.collapsed(offset: info.address.length),
            prefixIcon: Icons.location_on_outlined,
            onChanged: (val) {
              ref.read(activeResumeProvider.notifier).updatePersonalInfo(info.copyWith(address: val));
            },
          ),
          const SizedBox(height: 16),
          
          CustomTextField(
            label: 'LinkedIn Profile URL',
            hint: 'https://linkedin.com/in/johndoe',
            controller: TextEditingController(text: info.linkedin)
              ..selection = TextSelection.collapsed(offset: info.linkedin.length),
            prefixIcon: Icons.link,
            onChanged: (val) {
              ref.read(activeResumeProvider.notifier).updatePersonalInfo(info.copyWith(linkedin: val));
            },
          ),
          const SizedBox(height: 16),
          
          CustomTextField(
            label: 'GitHub Profile URL',
            hint: 'https://github.com/johndoe',
            controller: TextEditingController(text: info.github)
              ..selection = TextSelection.collapsed(offset: info.github.length),
            prefixIcon: Icons.code,
            onChanged: (val) {
              ref.read(activeResumeProvider.notifier).updatePersonalInfo(info.copyWith(github: val));
            },
          ),
          const SizedBox(height: 16),
          
          CustomTextField(
            label: 'Portfolio Website',
            hint: 'https://johndoe.dev',
            controller: TextEditingController(text: info.portfolio)
              ..selection = TextSelection.collapsed(offset: info.portfolio.length),
            prefixIcon: Icons.language,
            onChanged: (val) {
              ref.read(activeResumeProvider.notifier).updatePersonalInfo(info.copyWith(portfolio: val));
            },
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
