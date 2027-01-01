import 'package:finance_tracker/app/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    appCurrency.value = AppCurrency.idr;
  });

  group('Money.parseInput — IDR', () {
    test('whole number', () {
      expect(Money.parseInput('100000'), 100000);
      expect(Money.parseInput('0'), 0);
    });

    test('dot thousands separator', () {
      expect(Money.parseInput('100.000'), 100000);
      expect(Money.parseInput('1.000.000'), 1000000);
      expect(Money.parseInput('100.000.000'), 100000000);
    });

    test('comma decimal', () {
      expect(Money.parseInput('500,50'), 500.5);
      expect(Money.parseInput('5,5'), 5.5);
    });

    test('comma thousands (en_US user in IDR mode)', () {
      expect(Money.parseInput('100,000'), 100000);
      expect(Money.parseInput('1,234,567'), 1234567);
    });

    test('mixed format', () {
      expect(Money.parseInput('1.234,56'), 1234.56); // id_ID
      expect(Money.parseInput('1,234.56'), 1234.56); // en_US
    });

    test('strips currency symbol and spaces', () {
      expect(Money.parseInput('Rp 100.000'), 100000);
      expect(Money.parseInput('  50.000  '), 50000);
    });

    test('empty and invalid → 0', () {
      expect(Money.parseInput(''), 0);
      expect(Money.parseInput('   '), 0);
      expect(Money.parseInput('abc'), 0);
      expect(Money.parseInput('....'), 0);
    });
  });

  group('Money.parseInput — USD', () {
    setUp(() => appCurrency.value = AppCurrency.usd);

    test('whole dollars convert to IDR', () {
      expect(Money.parseInput('10'), 160000);
      expect(Money.parseInput('100'), 1600000);
    });

    test('decimal dollars', () {
      expect(Money.parseInput('10.50'), 168000);
      expect(Money.parseInput('6.25'), 100000);
    });

    test('thousands separator', () {
      expect(Money.parseInput('1,234.56'), 19752960);
    });

    test('strips \$ symbol', () {
      expect(Money.parseInput('\$10'), 160000);
      expect(Money.parseInput('\$1,234.56'), 19752960);
    });
  });

  group('Money.parseInputOrNull', () {
    test('empty → null', () {
      appCurrency.value = AppCurrency.idr;
      expect(Money.parseInputOrNull(''), isNull);
      expect(Money.parseInputOrNull('   '), isNull);
    });

    test('non-empty → parses', () {
      appCurrency.value = AppCurrency.idr;
      expect(Money.parseInputOrNull('100'), 100);
    });
  });

  group('Money.toDisplayInput — IDR', () {
    test('whole units', () {
      appCurrency.value = AppCurrency.idr;
      expect(Money.toDisplayInput(100000), '100000');
      expect(Money.toDisplayInput(0), '0');
      expect(Money.toDisplayInput(16000000), '16000000');
    });
  });

  group('Money.toDisplayInput — USD', () {
    setUp(() => appCurrency.value = AppCurrency.usd);

    test('roundtrip common values', () {
      // 160000 IDR = $10 — toDisplayInput "10" — parseInput 160000
      expect(Money.toDisplayInput(160000), '10');
      expect(Money.parseInput(Money.toDisplayInput(160000)), 160000);

      // 100000 IDR = $6.25
      expect(Money.toDisplayInput(100000), '6.25');
      expect(Money.parseInput(Money.toDisplayInput(100000)), 100000);

      // 50000 IDR = $3.125 — needs 3 decimals to roundtrip exactly
      expect(Money.toDisplayInput(50000), '3.125');
      expect(Money.parseInput(Money.toDisplayInput(50000)), 50000);

      // 168000 IDR = $10.50
      expect(Money.toDisplayInput(168000), '10.5');
      expect(Money.parseInput(Money.toDisplayInput(168000)), 168000);
    });

    test('trailing zeros trimmed', () {
      expect(Money.toDisplayInput(160000), '10'); // not "10.0000"
      expect(Money.toDisplayInput(100000), '6.25'); // not "6.2500"
      expect(Money.toDisplayInput(120000), '7.5'); // not "7.5000"
    });
  });
}