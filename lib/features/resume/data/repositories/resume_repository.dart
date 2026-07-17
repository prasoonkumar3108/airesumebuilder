import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../domain/models/resume_model.dart';

class ResumeRepository {
  Future<Directory> _getDirectory() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final resumesDir = Directory('${docsDir.path}/airesumebuilder/resumes');
    if (!await resumesDir.exists()) {
      await resumesDir.create(recursive: true);
    }
    return resumesDir;
  }

  Future<File> _getFile(String id) async {
    final dir = await _getDirectory();
    return File('${dir.path}/$id.json');
  }

  Future<List<Resume>> getResumes() async {
    try {
      final dir = await _getDirectory();
      final List<FileSystemEntity> entities = await dir.list().toList();
      final List<Resume> resumes = [];

      for (var entity in entities) {
        if (entity is File && entity.path.endsWith('.json')) {
          try {
            final content = await entity.readAsString();
            final json = jsonDecode(content) as Map<String, dynamic>;
            resumes.add(Resume.fromJson(json));
          } catch (e) {
            // Skip corrupted files
            print("Error loading resume file ${entity.path}: $e");
          }
        }
      }

      // Sort by updatedAt descending
      resumes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return resumes;
    } catch (e) {
      print("Error listing resumes: $e");
      return [];
    }
  }

  Future<Resume?> getResume(String id) async {
    try {
      final file = await _getFile(id);
      if (await file.exists()) {
        final content = await file.readAsString();
        final json = jsonDecode(content) as Map<String, dynamic>;
        return Resume.fromJson(json);
      }
    } catch (e) {
      print("Error reading resume $id: $e");
    }
    return null;
  }

  Future<void> saveResume(Resume resume) async {
    try {
      final file = await _getFile(resume.id);
      final jsonStr = jsonEncode(resume.toJson());
      await file.writeAsString(jsonStr);
    } catch (e) {
      print("Error saving resume ${resume.id}: $e");
      rethrow;
    }
  }

  Future<void> deleteResume(String id) async {
    try {
      final file = await _getFile(id);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print("Error deleting resume $id: $e");
      rethrow;
    }
  }

  Future<Resume?> duplicateResume(String id) async {
    final original = await getResume(id);
    if (original == null) return null;

    final copy = original.copyWith(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: '${original.title} Copy',
      updatedAt: DateTime.now(),
    );

    await saveResume(copy);
    return copy;
  }
}
