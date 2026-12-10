import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

const String studentName = 'Moch Rafael Firzallah';
const String studentId = '2415051083';

Future<Map<String, dynamic>> loadStudentData({
  String assetPath = 'assets/data/student_data.json',
}) async {
  try {
    final jsonString = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(jsonString);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Struktur root JSON harus berupa objek.');
    }
    return decoded;
  } on FormatException catch (e) {
    throw Exception('Format JSON tidak valid: ${e.message}');
  } catch (e) {
    throw Exception('Asset JSON tidak dapat dimuat ($assetPath): $e');
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Learning Dashboard - $studentId',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1565C0),
        useMaterial3: true,
      ),
      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<Map<String, dynamic>> studentFuture;

  @override
  void initState() {
    super.initState();
    studentFuture = loadStudentData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Dashboard'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: studentFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Gagal memuat data: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            studentFuture = loadStudentData();
                          });
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final data = snapshot.data!;
            final student = data['student'] as Map<String, dynamic>;
            final courses = data['courses'] as List<dynamic>;

            final int totalCredits = courses.fold<int>(
              0,
              (sum, item) => sum + ((item['credits'] as num?)?.toInt() ?? 0),
            );
            final int doneCount = courses
                .where((item) => item['status'] == 'done')
                .length;
            final int progressPercent = courses.isEmpty
                ? 0
                : ((doneCount / courses.length) * 100).round();

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                IdentityCard(
                  nim: student['nim'] as String? ?? studentId,
                  name: student['name'] as String? ?? studentName,
                  program: student['program'] as String? ?? '-',
                  semester: student['semester'] as String? ?? '-',
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    SummaryCard(
                      label: 'Topik',
                      value: '${courses.length}',
                      icon: Icons.menu_book_outlined,
                    ),
                    const SizedBox(width: 8),
                    SummaryCard(
                      label: 'Total SKS',
                      value: '$totalCredits',
                      icon: Icons.school_outlined,
                    ),
                    const SizedBox(width: 8),
                    SummaryCard(
                      label: 'Progress',
                      value: '$progressPercent%',
                      icon: Icons.trending_up,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Daftar Materi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...courses.map((rawCourse) {
                  final course = rawCourse as Map<String, dynamic>;
                  return CourseCard(
                    code: course['code'] as String? ?? '-',
                    title: course['title'] as String? ?? '-',
                    credits: (course['credits'] as num?)?.toInt() ?? 0,
                    status: course['status'] as String? ?? 'planned',
                    category: course['category'] as String? ?? 'Umum',
                  );
                }),
                const SizedBox(height: 16),
                const LearningNoteCard(),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, size: 18, color: Colors.black54),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '$studentId - $studentName • Data list dimuat dari JSON statik tanpa overflow',
                          style: TextStyle(color: Colors.black54, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class IdentityCard extends StatelessWidget {
  const IdentityCard({
    super.key,
    required this.nim,
    required this.name,
    required this.program,
    required this.semester,
  });

  final String nim;
  final String name;
  final String program;
  final String semester;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.blue.shade100),
      ),
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 34,
              backgroundImage: AssetImage('assets/images/profile.jpg'),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NIM: $nim',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Nama: $name',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$program • $semester',
                    style: const TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.shade100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: const Color(0xFF1565C0)),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1565C0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CourseCard extends StatelessWidget {
  const CourseCard({
    super.key,
    required this.code,
    required this.title,
    required this.credits,
    required this.status,
    required this.category,
  });

  final String code;
  final String title;
  final int credits;
  final String status;
  final String category;

  @override
  Widget build(BuildContext context) {
    final (String statusLabel, Color statusColor, IconData statusIcon) =
        switch (status) {
          'done' => ('Selesai', Colors.green.shade700, Icons.check_circle),
          'active' => ('Berjalan', Colors.orange.shade800, Icons.timelapse),
          _ => ('Terjadwal', Colors.blueGrey, Icons.schedule),
        };

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: statusColor.withValues(alpha: 0.12),
          child: Icon(statusIcon, color: statusColor),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('$code • $credits SKS • $category'),
        trailing: Text(
          statusLabel,
          style: TextStyle(
            color: statusColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class LearningNoteCard extends StatefulWidget {
  const LearningNoteCard({super.key});

  @override
  State<LearningNoteCard> createState() => _LearningNoteCardState();
}

class _LearningNoteCardState extends State<LearningNoteCard> {
  final TextEditingController _controller = TextEditingController();
  String _note = 'Fokus minggu ini: menguasai FutureBuilder dan layout Flutter.';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Catatan Belajar ($studentId)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: 'Tulis target belajar hari ini...',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _note = _controller.text.trim().isEmpty
                      ? 'Input masih kosong'
                      : _controller.text.trim();
                });
              },
              child: const Text('Simpan Catatan'),
            ),
            const SizedBox(height: 6),
            Text(_note),
          ],
        ),
      ),
    );
  }
}
