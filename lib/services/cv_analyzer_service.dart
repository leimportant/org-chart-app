class CvAnalysisResult {
  final int score;
  final List<CvSection> sections;
  final List<String> tips;
  final int wordCount;
  final int skillsFound;

  CvAnalysisResult({
    required this.score,
    required this.sections,
    required this.tips,
    required this.wordCount,
    required this.skillsFound,
  });
}

class CvSection {
  final String name;
  final bool found;
  final int points;
  CvSection({required this.name, required this.found, required this.points});
}

class CvAnalyzerService {
  static CvAnalysisResult analyze(String text) {
    final lower = text.toLowerCase();
    int score = 0;
    final sections = <CvSection>[];
    final tips = <String>[];

    // Check sections
    final sectionChecks = {
      'Contact Info': ['email', 'phone', 'telepon', 'hp', '@', 'linkedin'],
      'Education': ['education', 'pendidikan', 'university', 'universitas', 'degree', 'sarjana', 's1', 's2'],
      'Experience': ['experience', 'pengalaman', 'work', 'kerja', 'company', 'perusahaan'],
      'Skills': ['skill', 'keahlian', 'kemampuan', 'competenc', 'kompetensi'],
      'Summary/Objective': ['summary', 'objective', 'ringkasan', 'tentang', 'about', 'profile', 'profil'],
    };

    for (final entry in sectionChecks.entries) {
      final found = entry.value.any((kw) => lower.contains(kw));
      final points = found ? 15 : 0;
      score += points;
      sections.add(CvSection(name: entry.key, found: found, points: points));
      if (!found) {
        tips.add('Add "${entry.key}" section to your CV');
      }
    }

    // Word count scoring
    final wordCount = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    if (wordCount < 100) {
      tips.add('CV is too short. Aim for 300-700 words');
    } else if (wordCount > 1000) {
      tips.add('CV might be too long. Keep it concise (1-2 pages)');
      score += 5;
    } else if (wordCount >= 200 && wordCount <= 700) {
      score += 15;
    } else {
      score += 10;
    }

    // Skills keywords
    final skillKeywords = [
      'leadership', 'communication', 'teamwork', 'problem solving',
      'analytical', 'project management', 'microsoft', 'excel',
      'python', 'java', 'javascript', 'flutter', 'dart', 'sql',
      'marketing', 'sales', 'design', 'photoshop', 'figma',
      'management', 'planning', 'organization', 'english',
      'manajemen', 'komunikasi', 'kepemimpinan', 'analisis',
    ];
    int skillsFound = 0;
    for (final skill in skillKeywords) {
      if (lower.contains(skill)) skillsFound++;
    }
    if (skillsFound >= 5) {
      score += 10;
    } else if (skillsFound >= 3) {
      score += 5;
    } else {
      tips.add('Add more relevant skills/keywords');
    }

    // Action verbs
    final actionVerbs = ['managed', 'led', 'developed', 'created', 'implemented',
      'achieved', 'improved', 'increased', 'reduced', 'designed',
      'memimpin', 'mengembangkan', 'membuat', 'meningkatkan'];
    final hasActionVerbs = actionVerbs.any((v) => lower.contains(v));
    if (hasActionVerbs) {
      score += 5;
    } else {
      tips.add('Use action verbs (managed, developed, achieved, etc.)');
    }

    // Quantifiable achievements
    final hasNumbers = RegExp(r'\d+%|\d+\s*(year|tahun|client|project)').hasMatch(lower);
    if (hasNumbers) {
      score += 5;
    } else {
      tips.add('Add quantifiable achievements (e.g., "increased sales by 20%")');
    }

    score = score.clamp(0, 100);

    if (score >= 80) {
      tips.insert(0, 'Great CV! Minor improvements possible');
    } else if (score >= 60) {
      tips.insert(0, 'Good foundation, some areas to improve');
    } else {
      tips.insert(0, 'CV needs significant improvement');
    }

    return CvAnalysisResult(
      score: score,
      sections: sections,
      tips: tips,
      wordCount: wordCount,
      skillsFound: skillsFound,
    );
  }
}
