import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../features/resume/domain/models/resume_model.dart';

class PdfGenerator {
  static Future<Uint8List> generate(Resume resume, String templateId) async {
    final pdf = pw.Document();

    // Color definitions based on templates
    PdfColor primaryColor = PdfColors.blue900;
    PdfColor accentColor = PdfColors.blue700;
    PdfColor textColor = PdfColors.grey900;
    pw.Font headerFont = pw.Font.helveticaBold();
    pw.Font bodyFont = pw.Font.helvetica();

    // Map template style configurations
    switch (templateId) {
      case 'Modern':
        primaryColor = PdfColor.fromHex('#4A00E0');
        accentColor = PdfColor.fromHex('#8E2DE2');
        break;
      case 'Professional':
        primaryColor = PdfColor.fromHex('#0F2027');
        accentColor = PdfColor.fromHex('#203A43');
        break;
      case 'Minimal':
        primaryColor = PdfColors.black;
        accentColor = PdfColors.grey700;
        break;
      case 'Elegant':
        primaryColor = PdfColor.fromHex('#3E2723'); // Dark brown
        accentColor = PdfColor.fromHex('#5D4037');
        headerFont = pw.Font.timesBold();
        bodyFont = pw.Font.times();
        break;
      case 'Corporate':
        primaryColor = PdfColor.fromHex('#1A237E'); // Indigo
        accentColor = PdfColor.fromHex('#3949AB');
        break;
      case 'Creative':
        primaryColor = PdfColor.fromHex('#E0115F'); // Ruby Red
        accentColor = PdfColor.fromHex('#FF4081');
        break;
      case 'Blue':
        primaryColor = PdfColors.blue800;
        accentColor = PdfColors.blue500;
        break;
      case 'Black':
        primaryColor = PdfColors.black;
        accentColor = PdfColors.black;
        break;
      case 'Executive':
        primaryColor = PdfColor.fromHex('#111111');
        accentColor = PdfColor.fromHex('#444444');
        headerFont = pw.Font.timesBold();
        bodyFont = pw.Font.times();
        break;
      case 'Developer':
        primaryColor = PdfColor.fromHex('#003B46'); // Ocean teal
        accentColor = PdfColor.fromHex('#07575B');
        headerFont = pw.Font.courierBold();
        bodyFont = pw.Font.courier();
        break;
      default:
        primaryColor = PdfColors.blue900;
        accentColor = PdfColors.blue700;
    }

    // Load profile photo if it exists
    pw.MemoryImage? profileImage;
    if (resume.personalInfo.photoPath != null && resume.personalInfo.photoPath!.isNotEmpty) {
      try {
        final file = File(resume.personalInfo.photoPath!);
        if (file.existsSync()) {
          profileImage = pw.MemoryImage(file.readAsBytesSync());
        }
      } catch (e) {
        print("PDF image load error: $e");
      }
    }

    // Build PDF content
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (context) {
          // Check for templates that require sidebar structures
          if (templateId == 'Creative') {
            return [_buildCreativeLayout(resume, primaryColor, accentColor, profileImage, headerFont, bodyFont)];
          }
          
          return [
            _buildHeaderSection(resume, primaryColor, accentColor, profileImage, headerFont, bodyFont, templateId),
            pw.SizedBox(height: 16),
            if (resume.summary.isNotEmpty) ...[
              _buildSectionTitle('Professional Summary', primaryColor, headerFont, templateId),
              pw.Paragraph(
                text: resume.summary,
                style: pw.TextStyle(font: bodyFont, fontSize: 10, color: textColor),
              ),
              pw.SizedBox(height: 12),
            ],
            if (resume.experience.isNotEmpty) ...[
              _buildSectionTitle('Work Experience', primaryColor, headerFont, templateId),
              ...resume.experience.map((exp) => _buildExperienceItem(exp, bodyFont, headerFont)),
              pw.SizedBox(height: 12),
            ],
            if (resume.education.isNotEmpty) ...[
              _buildSectionTitle('Education', primaryColor, headerFont, templateId),
              ...resume.education.map((edu) => _buildEducationItem(edu, bodyFont, headerFont)),
              pw.SizedBox(height: 12),
            ],
            if (resume.projects.isNotEmpty) ...[
              _buildSectionTitle('Projects', primaryColor, headerFont, templateId),
              ...resume.projects.map((proj) => _buildProjectItem(proj, bodyFont, headerFont)),
              pw.SizedBox(height: 12),
            ],
            if (resume.skills.isNotEmpty) ...[
              _buildSectionTitle('Skills', primaryColor, headerFont, templateId),
              _buildSkillsSection(resume.skills, bodyFont),
              pw.SizedBox(height: 12),
            ],
            if (resume.languages.isNotEmpty || resume.certificates.isNotEmpty || resume.achievements.isNotEmpty) ...[
              _buildSectionTitle('Certifications & Extras', primaryColor, headerFont, templateId),
              _buildAdditionalSection(resume, bodyFont, headerFont),
              pw.SizedBox(height: 12),
            ],
            if (resume.references.isNotEmpty) ...[
              _buildSectionTitle('References', primaryColor, headerFont, templateId),
              _buildReferencesSection(resume.references, bodyFont, headerFont),
            ]
          ];
        },
      ),
    );

    return pdf.save();
  }

  // 1. Build Header Section based on active layout style
  static pw.Widget _buildHeaderSection(
    Resume resume,
    PdfColor primary,
    PdfColor accent,
    pw.MemoryImage? photo,
    pw.Font headerFont,
    pw.Font bodyFont,
    String templateId,
  ) {
    final info = resume.personalInfo;
    
    // Renders circular/square profile picture
    pw.Widget photoWidget = pw.SizedBox();
    if (photo != null) {
      photoWidget = pw.Container(
        margin: const pw.EdgeInsets.only(right: 16),
        width: 65,
        height: 65,
        decoration: pw.BoxDecoration(
          shape: templateId == 'Minimal' || templateId == 'Developer' ? pw.BoxShape.rectangle : pw.BoxShape.circle,
          image: pw.DecorationImage(image: photo, fit: pw.BoxFit.cover),
        ),
      );
    }

    final contactInfoText = [
      if (info.email.isNotEmpty) info.email,
      if (info.phone.isNotEmpty) info.phone,
      if (info.address.isNotEmpty) info.address,
    ].join('  |  ');

    final linkInfoText = [
      if (info.linkedin.isNotEmpty) info.linkedin,
      if (info.github.isNotEmpty) info.github,
      if (info.portfolio.isNotEmpty) info.portfolio,
    ].join('  |  ');

    if (templateId == 'Professional') {
      return pw.Container(
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
          color: primary,
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Row(
              children: [
                photoWidget,
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      info.name,
                      style: pw.TextStyle(font: headerFont, fontSize: 20, color: PdfColors.white),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      contactInfoText,
                      style: pw.TextStyle(font: bodyFont, fontSize: 8, color: PdfColors.grey300),
                    ),
                    if (linkInfoText.isNotEmpty) ...[
                      pw.SizedBox(height: 2),
                      pw.Text(
                        linkInfoText,
                        style: pw.TextStyle(font: bodyFont, fontSize: 8, color: PdfColors.grey300),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    }

    if (templateId == 'Executive') {
      return pw.Column(
        children: [
          pw.Container(
            height: 1,
            color: primary,
            margin: const pw.EdgeInsets.only(bottom: 4),
          ),
          pw.Center(
            child: pw.Text(
              info.name.toUpperCase(),
              style: pw.TextStyle(font: headerFont, fontSize: 22, color: primary, letterSpacing: 1.5),
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Center(
            child: pw.Text(
              contactInfoText,
              style: pw.TextStyle(font: bodyFont, fontSize: 9, color: PdfColors.grey800),
            ),
          ),
          if (linkInfoText.isNotEmpty) ...[
            pw.SizedBox(height: 2),
            pw.Center(
              child: pw.Text(
                linkInfoText,
                style: pw.TextStyle(font: bodyFont, fontSize: 8, color: PdfColors.grey700),
              ),
            ),
          ],
          pw.Container(
            height: 1,
            color: primary,
            margin: const pw.EdgeInsets.only(top: 6),
          ),
        ],
      );
    }

    // Default centered/left-aligned layouts (Modern, Minimal, Blue Accent, Black, Developer etc.)
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        photoWidget,
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                info.name,
                style: pw.TextStyle(font: headerFont, fontSize: 22, color: primary),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                contactInfoText,
                style: pw.TextStyle(font: bodyFont, fontSize: 9, color: PdfColors.grey800),
              ),
              if (linkInfoText.isNotEmpty) ...[
                pw.SizedBox(height: 2),
                pw.Text(
                  linkInfoText,
                  style: pw.TextStyle(font: bodyFont, fontSize: 8, color: accent),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // 2. Build Title Header with Divider matching active template style
  static pw.Widget _buildSectionTitle(String title, PdfColor color, pw.Font font, String templateId) {
    if (templateId == 'Minimal') {
      return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(height: 10),
          pw.Text(
            title.toUpperCase(),
            style: pw.TextStyle(font: font, fontSize: 11, color: color, letterSpacing: 1),
          ),
          pw.Container(
            height: 0.5,
            color: PdfColors.grey400,
            margin: const pw.EdgeInsets.only(top: 2, bottom: 8),
          ),
        ],
      );
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(height: 12),
        pw.Text(
          title,
          style: pw.TextStyle(font: font, fontSize: 12, color: color),
        ),
        pw.Container(
          height: 1.5,
          color: color,
          margin: const pw.EdgeInsets.only(top: 3, bottom: 8),
        ),
      ],
    );
  }

  // 3. Build Work Experience Item
  static pw.Widget _buildExperienceItem(Experience exp, pw.Font bodyFont, pw.Font headerFont) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                '${exp.role} at ${exp.company}',
                style: pw.TextStyle(font: headerFont, fontSize: 10, color: PdfColors.black),
              ),
              pw.Text(
                '${exp.startDate} - ${exp.endDate}',
                style: pw.TextStyle(font: bodyFont, fontSize: 9, color: PdfColors.grey700),
              ),
            ],
          ),
          if (exp.description.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              exp.description,
              style: pw.TextStyle(font: bodyFont, fontSize: 8.5, color: PdfColors.grey800),
            ),
          ],
        ],
      ),
    );
  }

  // 4. Build Education Item
  static pw.Widget _buildEducationItem(Education edu, pw.Font bodyFont, pw.Font headerFont) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                '${edu.degree} in ${edu.fieldOfStudy}',
                style: pw.TextStyle(font: headerFont, fontSize: 9.5, color: PdfColors.black),
              ),
              pw.Text(
                edu.institution,
                style: pw.TextStyle(font: bodyFont, fontSize: 9, color: PdfColors.grey700),
              ),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                '${edu.startDate} - ${edu.endDate}',
                style: pw.TextStyle(font: bodyFont, fontSize: 8.5, color: PdfColors.grey700),
              ),
              if (edu.grade != null && edu.grade!.isNotEmpty)
                pw.Text(
                  'GPA: ${edu.grade}',
                  style: pw.TextStyle(font: bodyFont, fontSize: 8, color: PdfColors.grey600),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // 5. Build Project Item
  static pw.Widget _buildProjectItem(Project proj, pw.Font bodyFont, pw.Font headerFont) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                proj.name,
                style: pw.TextStyle(font: headerFont, fontSize: 10, color: PdfColors.black),
              ),
              if (proj.link != null)
                pw.Text(
                  proj.link!,
                  style: pw.TextStyle(font: bodyFont, fontSize: 8, color: PdfColors.blue700),
                ),
            ],
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            'Role: ${proj.role}  |  Techs: ${proj.technologies.join(', ')}',
            style: pw.TextStyle(font: bodyFont, fontSize: 8, color: PdfColors.grey700, fontItalic: bodyFont),
          ),
          if (proj.description.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              proj.description,
              style: pw.TextStyle(font: bodyFont, fontSize: 8.5, color: PdfColors.grey800),
            ),
          ],
        ],
      ),
    );
  }

  // 6. Build Skills List Section
  static pw.Widget _buildSkillsSection(List<Skill> skills, pw.Font bodyFont) {
    final skillTexts = skills.map((s) => '${s.name} (${s.level})').join('  •  ');
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Text(
        skillTexts,
        style: pw.TextStyle(font: bodyFont, fontSize: 9, color: PdfColors.grey800),
      ),
    );
  }

  // 7. Build Certificates, Languages, Achievements grid
  static pw.Widget _buildAdditionalSection(Resume resume, pw.Font bodyFont, pw.Font headerFont) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (resume.languages.isNotEmpty)
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Languages', style: pw.TextStyle(font: headerFont, fontSize: 9)),
                pw.SizedBox(height: 4),
                ...resume.languages.map((l) => pw.Text('${l.name} (${l.proficiency})', style: pw.TextStyle(font: bodyFont, fontSize: 8))),
              ],
            ),
          ),
        if (resume.certificates.isNotEmpty)
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Certificates', style: pw.TextStyle(font: headerFont, fontSize: 9)),
                pw.SizedBox(height: 4),
                ...resume.certificates.map((c) => pw.Text('${c.name} (${c.issuer})', style: pw.TextStyle(font: bodyFont, fontSize: 8))),
              ],
            ),
          ),
        if (resume.achievements.isNotEmpty)
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Achievements', style: pw.TextStyle(font: headerFont, fontSize: 9)),
                pw.SizedBox(height: 4),
                ...resume.achievements.map((a) => pw.Text(a.title, style: pw.TextStyle(font: bodyFont, fontSize: 8))),
              ],
            ),
          ),
      ],
    );
  }

  // 8. Build References Section
  static pw.Widget _buildReferencesSection(List<Reference> references, pw.Font bodyFont, pw.Font headerFont) {
    return pw.Row(
      children: references.map((r) => pw.Expanded(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(r.name, style: pw.TextStyle(font: headerFont, fontSize: 9)),
            pw.Text('${r.relationship} at ${r.company}', style: pw.TextStyle(font: bodyFont, fontSize: 8)),
            pw.Text('Email: ${r.email}', style: pw.TextStyle(font: bodyFont, fontSize: 7.5)),
            pw.Text('Phone: ${r.phone}', style: pw.TextStyle(font: bodyFont, fontSize: 7.5)),
          ],
        ),
      )).toList(),
    );
  }

  // 9. Build Sidebar-structured Layout for Creative Template
  static pw.Widget _buildCreativeLayout(
    Resume resume,
    PdfColor primary,
    PdfColor accent,
    pw.MemoryImage? photo,
    pw.Font headerFont,
    pw.Font bodyFont,
  ) {
    final info = resume.personalInfo;
    
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Left Column (Sidebar)
        pw.Container(
          width: 150,
          padding: const pw.EdgeInsets.only(right: 12),
          decoration: const pw.BoxDecoration(
            border: pw.Border(right: pw.BorderSide(color: PdfColors.grey300, width: 1)),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (photo != null) ...[
                pw.Center(
                  child: pw.Container(
                    width: 70,
                    height: 70,
                    decoration: pw.BoxDecoration(
                      shape: pw.BoxShape.circle,
                      image: pw.DecorationImage(image: photo, fit: pw.BoxFit.cover),
                    ),
                  ),
                ),
                pw.SizedBox(height: 12),
              ],
              pw.Text(info.name, style: pw.TextStyle(font: headerFont, fontSize: 16, color: primary)),
              pw.SizedBox(height: 16),
              pw.Text('Contact', style: pw.TextStyle(font: headerFont, fontSize: 10, color: primary)),
              pw.SizedBox(height: 4),
              pw.Text(info.email, style: pw.TextStyle(font: bodyFont, fontSize: 8)),
              pw.Text(info.phone, style: pw.TextStyle(font: bodyFont, fontSize: 8)),
              pw.Text(info.address, style: pw.TextStyle(font: bodyFont, fontSize: 8)),
              if (info.linkedin.isNotEmpty) ...[
                pw.SizedBox(height: 6),
                pw.Text('LinkedIn', style: pw.TextStyle(font: headerFont, fontSize: 8)),
                pw.Text(info.linkedin, style: pw.TextStyle(font: bodyFont, fontSize: 7, color: accent)),
              ],
              if (info.github.isNotEmpty) ...[
                pw.SizedBox(height: 6),
                pw.Text('GitHub', style: pw.TextStyle(font: headerFont, fontSize: 8)),
                pw.Text(info.github, style: pw.TextStyle(font: bodyFont, fontSize: 7, color: accent)),
              ],
              if (resume.skills.isNotEmpty) ...[
                pw.SizedBox(height: 16),
                pw.Text('Skills', style: pw.TextStyle(font: headerFont, fontSize: 10, color: primary)),
                pw.SizedBox(height: 4),
                ...resume.skills.map((s) => pw.Text('• ${s.name} (${s.level})', style: pw.TextStyle(font: bodyFont, fontSize: 8))),
              ],
              if (resume.languages.isNotEmpty) ...[
                pw.SizedBox(height: 16),
                pw.Text('Languages', style: pw.TextStyle(font: headerFont, fontSize: 10, color: primary)),
                pw.SizedBox(height: 4),
                ...resume.languages.map((l) => pw.Text('• ${l.name} (${l.proficiency})', style: pw.TextStyle(font: bodyFont, fontSize: 8))),
              ],
            ],
          ),
        ),
        
        // Right Column (Main content)
        pw.Expanded(
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(left: 12),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (resume.summary.isNotEmpty) ...[
                  _buildSectionTitle('Summary', primary, headerFont, 'Creative'),
                  pw.Text(resume.summary, style: pw.TextStyle(font: bodyFont, fontSize: 9)),
                ],
                if (resume.experience.isNotEmpty) ...[
                  _buildSectionTitle('Experience', primary, headerFont, 'Creative'),
                  ...resume.experience.map((exp) => _buildExperienceItem(exp, bodyFont, headerFont)),
                ],
                if (resume.education.isNotEmpty) ...[
                  _buildSectionTitle('Education', primary, headerFont, 'Creative'),
                  ...resume.education.map((edu) => _buildEducationItem(edu, bodyFont, headerFont)),
                ],
                if (resume.projects.isNotEmpty) ...[
                  _buildSectionTitle('Projects', primary, headerFont, 'Creative'),
                  ...resume.projects.map((proj) => _buildProjectItem(proj, bodyFont, headerFont)),
                ],
                if (resume.certificates.isNotEmpty) ...[
                  _buildSectionTitle('Certifications', primary, headerFont, 'Creative'),
                  ...resume.certificates.map((c) => pw.Text('${c.name} (${c.issuer})', style: pw.TextStyle(font: bodyFont, fontSize: 8))),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
