import 'dart:convert';
import 'dart:html' as html;

import '../models/portfolio_data.dart';

void updatePortfolioSeo(PortfolioData data) {
  final name = data.about.name.trim();
  final profession = data.about.profession.trim();
  final summary = data.about.summary.trim();
  final pageTitle = name.isEmpty
      ? 'Portfolio'
      : '$name | ${profession.isEmpty ? 'Portfolio' : '$profession Portfolio'}';
  final description = summary.isEmpty
      ? 'Profile, projects, and contact details for this portfolio.'
      : summary;
  final canonicalUrl =
      html.document.head
          ?.querySelector('link[rel="canonical"]')
          ?.getAttribute('href') ??
      '';

  html.document.title = pageTitle;
  _setMeta(name: 'description', content: description);
  _setMeta(name: 'keywords', content: _keywords(data));
  _setMeta(name: 'author', content: name);
  _setMeta(property: 'og:url', content: canonicalUrl);
  _setMeta(property: 'og:title', content: pageTitle);
  _setMeta(property: 'og:description', content: description);
  _setMeta(
    property: 'og:site_name',
    content: name.isEmpty ? 'Portfolio' : name,
  );
  _setMeta(name: 'twitter:title', content: pageTitle);
  _setMeta(name: 'twitter:description', content: description);

  final sameAs = [
    data.contactInfo.githubUrl.trim(),
    data.contactInfo.linkedinUrl.trim(),
  ].where(_isWebUrl).toList();
  final structuredData = html.document.getElementById(
    'portfolio-person-jsonld',
  );
  if (name.isEmpty) {
    structuredData?.remove();
    return;
  }

  final person = <String, Object>{
    '@context': 'https://schema.org',
    '@type': 'Person',
    'name': name,
    'url': canonicalUrl,
  };
  if (profession.isNotEmpty) person['jobTitle'] = profession;
  if (sameAs.isNotEmpty) person['sameAs'] = sameAs;

  for (final item in data.training) {
    final program = item.name.trim().toLowerCase();
    final institution = item.institution.trim();
    if (institution.isNotEmpty &&
        (program.startsWith('bs ') ||
            program.startsWith('bsc ') ||
            program.contains('bachelor') ||
            program.contains('degree'))) {
      person['alumniOf'] = {
        '@type': 'EducationalOrganization',
        'name': institution,
      };
      break;
    }
  }

  final skills = data.skills
      .map((skill) => skill.name.trim())
      .where((skill) => skill.isNotEmpty)
      .toList();
  if (skills.isNotEmpty) person['knowsAbout'] = skills;

  final script =
      structuredData is html.ScriptElement
            ? structuredData
            : html.ScriptElement()
        ..id = 'portfolio-person-jsonld'
        ..type = 'application/ld+json';
  script.text = jsonEncode(person);
  if (script.parent == null) html.document.head?.append(script);
}

String _keywords(PortfolioData data) {
  return {
    data.about.name.trim(),
    ...data.skills.map((skill) => skill.name.trim()),
    ...data.projects.map((project) => project.name.trim()),
  }.where((keyword) => keyword.isNotEmpty).join(', ');
}

bool _isWebUrl(String value) {
  final uri = Uri.tryParse(value);
  return uri != null &&
      uri.host.isNotEmpty &&
      (uri.scheme == 'https' || uri.scheme == 'http');
}

void _setMeta({String? name, String? property, required String content}) {
  final head = html.document.head;
  if (head == null) return;

  final selector = name != null
      ? 'meta[name="$name"]'
      : 'meta[property="$property"]';
  final existing = head.querySelector(selector);
  final element = existing is html.MetaElement ? existing : html.MetaElement()
    ..setAttribute(name != null ? 'name' : 'property', name ?? property!);
  element.content = content;
  if (element.parent == null) head.append(element);
}
