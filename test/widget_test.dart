import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ikram_portpolio/main.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/pages/portfolio_page.dart';
import 'package:ikram_portpolio/services/portfolio_store.dart';

void main() {
  test('contact availability round-trips through Firestore data', () {
    final contactInfo = ContactInfo.fromJson({
      'email': '',
      'githubUrl': '',
      'linkedinUrl': '',
      'availability': 'Open to internships',
    });

    expect(contactInfo.availability, 'Open to internships');
    expect(contactInfo.toJson()['availability'], 'Open to internships');
  });

  testWidgets('portfolio page renders primary content', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final store = PortfolioStore.withPortfolioData(_portfolioDataFixture());
    await tester.pumpWidget(PortfolioApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('AVAILABLE FOR OPPORTUNITIES'), findsOneWidget);
    expect(find.text('Ikram AI'), findsOneWidget);
  });

  testWidgets('section navigation remains usable on desktop and mobile', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      PortfolioApp(
        store: PortfolioStore.withPortfolioData(_portfolioDataFixture()),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> visit(String label, {required bool mobile}) async {
      if (mobile) {
        await tester.tap(find.byTooltip('Toggle navigation'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text(label).hitTestable().first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$label layout');
    }

    for (final section in ['About', 'Skills', 'Projects', 'Experience']) {
      await visit(section, mobile: false);
    }
    await visit('Certificates', mobile: false);
    expect(
      ModalRoute.of(
        tester.element(find.byType(PortfolioPage).hitTestable().first),
      )?.settings.name,
      '/certificates',
    );
    expect(find.text('Verify Credential'), findsWidgets);
    final lastCredentialButton = find
        .widgetWithText(OutlinedButton, 'Verify Credential')
        .last;
    await tester.ensureVisible(lastCredentialButton);
    await tester.pumpAndSettle();
    expect(
      tester
          .getRect(lastCredentialButton)
          .overlaps(tester.getRect(find.text('Ikram AI').hitTestable().first)),
      isFalse,
    );

    await visit('Contact', mobile: false);
    expect(find.text('Send Message'), findsOneWidget);
    final sendButton = find.widgetWithText(ElevatedButton, 'Send Message');
    expect(tester.getBottomRight(sendButton).dy, lessThan(900));
    expect(
      tester
          .getRect(sendButton)
          .overlaps(tester.getRect(find.text('Ikram AI').hitTestable().first)),
      isFalse,
    );
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    for (final section in [
      'Home',
      'About',
      'Skills',
      'Projects',
      'Experience',
      'Certificates',
      'Contact',
    ]) {
      await visit(section, mobile: true);
    }

    await tester.ensureVisible(sendButton);
    await tester.pumpAndSettle();
    expect(find.text('Send Message'), findsOneWidget);
    expect(tester.getBottomRight(sendButton).dy, lessThanOrEqualTo(844));
    expect(
      tester
          .getRect(sendButton)
          .overlaps(tester.getRect(find.text('Ikram AI').hitTestable().first)),
      isFalse,
    );
  });
}

PortfolioData _portfolioDataFixture() {
  return PortfolioData(
    about: About(
      name: 'Test Portfolio Owner',
      profession: 'Software Developer',
      summary: 'A portfolio fixture for responsive widget tests.',
    ),
    skills: [],
    projects: [],
    training: [],
    certificates: [
      Certificate(
        name: 'Test Credential',
        institution: 'Test Issuer',
        year: '2025',
        url: 'https://example.com/credential',
      ),
    ],
    contactInfo: ContactInfo(
      email: 'owner@example.com',
      githubUrl: '',
      linkedinUrl: '',
      availability: 'Available for opportunities',
    ),
  );
}
