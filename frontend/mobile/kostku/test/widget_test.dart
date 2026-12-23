import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kostku/api.dart';
import 'package:kostku/main.dart';
import 'package:kostku/pengelola_dashboard.dart';
import 'package:kostku/penghuni_dashboard.dart';
import 'package:kostku/ui_widgets.dart';

void main() {
  testWidgets('KostKu landing app renders top bar, bottom navigation, and auth tab', (WidgetTester tester) async {
    await tester.pumpWidget(const KostkuApp());

    expect(find.text('KostKu'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Cari'), findsOneWidget);
    expect(find.text('Info'), findsOneWidget);
    expect(find.text('Akun'), findsOneWidget);

    await tester.tap(find.text('Akun'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsWidgets);
    expect(find.text('Daftar'), findsOneWidget);

    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Buat Akun Baru'), findsOneWidget);
    expect(find.text('Calon Penghuni'), findsOneWidget);
    expect(find.text('Pemilik Kos'), findsOneWidget);
  });

  testWidgets('Penghuni dashboard renders 5-tab mobile navigation cleanly', (WidgetTester tester) async {
    const user = UserModel(
      id: 2,
      role: 'penghuni',
      nama: 'Budi Santoso',
      email: 'budi@example.com',
      noHp: '08123456789',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildKostkuTheme(),
        home: PenghuniDashboardScreen(
          user: user,
          onLogout: () {},
          onBackToLanding: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Panel Penghuni'), findsOneWidget);
    expect(find.text('Ringkasan'), findsOneWidget);
    expect(find.text('Tagihan'), findsOneWidget);
    expect(find.text('Bayar'), findsOneWidget);
    expect(find.text('Tiket'), findsOneWidget);
    expect(find.text('Info Kos'), findsOneWidget);
  });

  testWidgets('Pengelola dashboard renders 5-tab navigation and Lainnya menu cleanly', (WidgetTester tester) async {
    const user = UserModel(
      id: 1,
      role: 'pengelola',
      nama: 'Ibu Sari',
      email: 'sari@example.com',
      noHp: '08123456780',
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildKostkuTheme(),
        home: PengelolaDashboardScreen(
          user: user,
          onLogout: () {},
          onBackToLanding: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Panel Pengelola'), findsOneWidget);
    expect(find.text('Ringkasan'), findsOneWidget);
    expect(find.text('Kamar'), findsOneWidget);
    expect(find.text('Tagihan'), findsOneWidget);
    expect(find.text('Bayar'), findsOneWidget);
    expect(find.text('Lainnya'), findsOneWidget);

    await tester.tap(find.text('Lainnya'));
    await tester.pump();

    expect(find.text('Penghuni & Kontrak Sewa'), findsOneWidget);
    expect(find.text('Tiket Laporan Kerusakan'), findsOneWidget);
    expect(find.text('Pengaturan Info Kos'), findsOneWidget);
  });
}
