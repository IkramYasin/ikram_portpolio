import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'common.dart';

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionBlock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            label: '04 / EXPERIENCE',
            title: 'Education &',
            accent: 'development practice.',
          ),
          const SizedBox(height: 35),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 50,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Education',
                      style: TextStyle(
                        color: AppColors.cyan,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _TimelineItem(
                      date: '2022 - Present',
                      title: 'Bachelor of Science in Computer Science (BSCS)',
                      institution: 'University of Turbat, Balochistan, Pakistan',
                      description:
                          'Core coursework in software engineering, data structures, database management systems, and intelligent systems, paired with hands-on mobile application development.',
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Technical Training',
                      style: TextStyle(
                        color: AppColors.cyan,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _TimelineItem(
                      date: '2024',
                      title: 'IBM: Introduction to Mobile App Development',
                      institution: 'IBM via Coursera',
                      description: 'Flutter and Dart mobile application development fundamentals.',
                    ),
                    _TimelineItem(
                      date: '2024',
                      title: 'IBM: Introduction to Software Engineering',
                      institution: 'IBM via Coursera',
                      description: 'Software development lifecycle, Agile practices, and testing.',
                    ),
                    _TimelineItem(
                      date: '2024',
                      title: 'Google: Crash Course on Python',
                      institution: 'Google via Coursera',
                      description: 'Python programming fundamentals and scripting.',
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 30),
              Expanded(
                flex: 50,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Development Practice',
                      style: TextStyle(
                        color: AppColors.cyan,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _TimelineItem(
                      date: '2024 - Present',
                      title: 'Mobile Application Development (Flutter & Dart)',
                      institution: 'Personal Projects',
                      description:
                          'Designing and building cross-platform mobile experiences such as Sehat Balochistan and Smart Restaurant Management Ecosystem with clean state architecture.',
                    ),
                    const SizedBox(height: 30),
                    _TimelineItem(
                      date: '2024',
                      title: 'AI & Software Engineering Training',
                      institution: 'Self-directed Learning',
                      description:
                        'Practicing Python, Java, SQL and Git/GitHub workflows while exploring cybersecurity analysis through ThreatLens and Guardian-X.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final String date;
  final String title;
  final String institution;
  final String description;

  const _TimelineItem({
    required this.date,
    required this.title,
    required this.institution,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: AppColors.cyan,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                date,
                style: AppText.body(
                  size: 11,
                  color: AppColors.muted,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: AppText.body(
            size: 13,
            weight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          institution,
          style: AppText.body(
            size: 11.5,
            color: AppColors.cyan,
            weight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          description,
          style: AppText.body(
            size: 11.5,
            color: AppColors.muted,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
