import 'package:flutter_test/flutter_test.dart';
import 'package:suplain_application/core/utils/formatter_number.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';

void main() {
  group('NumberFormat', () {
    group('formatStock', () {
      test('formats integer values without decimals', () {
        expect(NumberFormat.formatStock(5), equals('5'));
        expect(NumberFormat.formatStock(1000), equals('1.000'));
        expect(NumberFormat.formatStock(1000000), equals('1.000.000'));
      });

      test('formats decimal values with trailing zeros removed', () {
        expect(NumberFormat.formatStock(5.5), equals('5,5'));
        expect(NumberFormat.formatStock(5.50), equals('5,5'));
        expect(NumberFormat.formatStock(1.250), equals('1,25'));
        expect(NumberFormat.formatStock(10.0), equals('10'));
      });

      test('handles negative values', () {
        expect(NumberFormat.formatStock(-5), equals('-5'));
        expect(NumberFormat.formatStock(-1.5), equals('-1,5'));
      });

      test('handles zero', () {
        expect(NumberFormat.formatStock(0), equals('0'));
        expect(NumberFormat.formatStock(0.0), equals('0'));
      });

      test('formats thousands separators correctly', () {
        expect(NumberFormat.formatStock(1234), equals('1.234'));
        expect(NumberFormat.formatStock(1234567.89), equals('1.234.567,89'));
        expect(NumberFormat.formatStock(999999999), equals('999.999.999'));
      });
    });

    group('parseNumericInput', () {
      test('parses plain integer strings', () {
        expect(NumberFormat.parseNumericInput('0'), equals(0.0));
        expect(NumberFormat.parseNumericInput('1500'), equals(1500.0));
        expect(NumberFormat.parseNumericInput('1000000'), equals(1000000.0));
      });

      test('parses decimal strings', () {
        expect(NumberFormat.parseNumericInput('5.5'), equals(5.5));
        expect(NumberFormat.parseNumericInput('12.75'), equals(12.75));
      });

      test('tolerates comma thousands grouping', () {
        expect(NumberFormat.parseNumericInput('1,500'), equals(1500.0));
      });

      test('returns 0.0 for empty or whitespace input (no crash)', () {
        expect(NumberFormat.parseNumericInput(''), equals(0.0));
        expect(NumberFormat.parseNumericInput('   '), equals(0.0));
        expect(NumberFormat.parseNumericInput(null), equals(0.0));
      });

      test('returns 0.0 for non-numeric input (no crash)', () {
        expect(NumberFormat.parseNumericInput('abc'), equals(0.0));
        expect(NumberFormat.parseNumericInput('12abc'), equals(0.0));
      });
    });

    group('rupiahFormat', () {
      test('formats positive values with Rp prefix', () {
        expect(NumberFormat.rupiahFormat(0), equals('Rp 0'));
        expect(NumberFormat.rupiahFormat(5000), equals('Rp 5.000'));
        expect(NumberFormat.rupiahFormat(1000000), equals('Rp 1.000.000'));
        expect(NumberFormat.rupiahFormat(1500000), equals('Rp 1.500.000'));
      });

      test('formats decimal values correctly', () {
        // rupiahFormat rounds to integer Rupiah
        expect(NumberFormat.rupiahFormat(1500.50), equals('Rp 1.501'));
        expect(NumberFormat.rupiahFormat(1500.0), equals('Rp 1.500'));
      });

      test('handles negative values with minus sign before Rp', () {
        expect(NumberFormat.rupiahFormat(-5000), equals('-Rp 5.000'));
        expect(NumberFormat.rupiahFormat(-1500000), equals('-Rp 1.500.000'));
      });
    });
  });

  group('api_helpers', () {
    group('parseListResponse', () {
      test('returns empty list for null', () {
        expect(parseListResponse(null), isEmpty);
      });

      test('returns list as-is for direct list', () {
        final list = [
          {'id': 1},
          {'id': 2},
        ];
        expect(parseListResponse(list), equals(list));
      });

      test('extracts data from map with data key', () {
        final response = {
          'data': [
            {'id': 1},
            {'id': 2},
          ],
        };
        expect(
          parseListResponse(response),
          equals([
            {'id': 1},
            {'id': 2},
          ]),
        );
      });

      test('wraps single map in data as list', () {
        final response = {
          'data': {'id': 1, 'name': 'test'},
        };
        expect(
          parseListResponse(response),
          equals([
            {'id': 1, 'name': 'test'},
          ]),
        );
      });

      test('returns empty list for unknown structure', () {
        expect(parseListResponse('invalid'), isEmpty);
        expect(parseListResponse(123), isEmpty);
        expect(parseListResponse({'other': 'value'}), isEmpty);
      });
    });

    group('parseNum', () {
      test('returns double for int', () {
        expect(parseNum(5), equals(5.0));
        expect(parseNum(0), equals(0.0));
        expect(parseNum(-10), equals(-10.0));
      });

      test('returns double for double', () {
        expect(parseNum(5.5), equals(5.5));
        expect(parseNum(0.0), equals(0.0));
      });

      test('parses string numbers', () {
        expect(parseNum('5'), equals(5.0));
        expect(parseNum('5.5'), equals(5.5));
        expect(parseNum('-10.25'), equals(-10.25));
      });

      test('returns 0 for invalid strings', () {
        expect(parseNum('abc'), equals(0.0));
        expect(parseNum(''), equals(0.0));
      });

      test('returns 0 for null', () {
        expect(parseNum(null), equals(0.0));
      });
    });

    group('parseInt', () {
      test('returns int for int', () {
        expect(parseInt(5), equals(5));
        expect(parseInt(-10), equals(-10));
      });

      test('truncates double', () {
        expect(parseInt(5.9), equals(5));
        expect(parseInt(-5.9), equals(-5));
      });

      test('parses string integers', () {
        expect(parseInt('5'), equals(5));
        expect(parseInt('-10'), equals(-10));
      });

      test('returns 0 for invalid', () {
        expect(parseInt('abc'), equals(0));
        expect(parseInt(null), equals(0));
      });
    });

    group('formatDateIndonesian', () {
      test('formats ISO date string', () {
        expect(formatDateIndonesian('2024-01-15'), equals('15/01/2024'));
        expect(formatDateIndonesian('2024-12-04'), equals('04/12/2024'));
      });

      test('formats date with time', () {
        expect(
          formatDateIndonesian('2024-01-15T10:30:00'),
          equals('15/01/2024'),
        );
      });

      test('returns original string for invalid format', () {
        expect(formatDateIndonesian('invalid'), equals('invalid'));
        expect(formatDateIndonesian(null), equals('-'));
      });
    });

    group('formatDateTimeIndonesian', () {
      test('formats ISO datetime string', () {
        expect(
          formatDateTimeIndonesian('2024-01-15T10:30:00'),
          equals('15/01/2024 10:30'),
        );
        expect(
          formatDateTimeIndonesian('2024-12-04T23:05:00'),
          equals('04/12/2024 23:05'),
        );
      });

      test('returns original string for invalid format', () {
        expect(formatDateTimeIndonesian('invalid'), equals('invalid'));
        expect(formatDateTimeIndonesian(null), equals('-'));
      });
    });

    group('getOrderStatusLabel', () {
      test('returns Indonesian labels for known statuses', () {
        expect(getOrderStatusLabel('pending'), equals('Menunggu Konfirmasi'));
        expect(getOrderStatusLabel('confirmed'), equals('Dikonfirmasi'));
        expect(getOrderStatusLabel('rejected'), equals('Ditolak'));
        expect(getOrderStatusLabel('completed'), equals('Selesai'));
        expect(getOrderStatusLabel('cancelled'), equals('Dibatalkan'));
      });

      test('returns original status for unknown', () {
        expect(getOrderStatusLabel('unknown'), equals('unknown'));
        expect(getOrderStatusLabel(null), equals('Tidak diketahui'));
        expect(
          getOrderStatusLabel(''),
          equals(''),
        ); // empty string returns empty
      });

      test('is case insensitive', () {
        expect(getOrderStatusLabel('PENDING'), equals('Menunggu Konfirmasi'));
        expect(getOrderStatusLabel('Confirmed'), equals('Dikonfirmasi'));
      });
    });

    group('getPaymentStatusLabel', () {
      test('returns Indonesian labels for known statuses', () {
        expect(getPaymentStatusLabel('paid'), equals('Lunas'));
        expect(getPaymentStatusLabel('pending'), equals('Menunggu Pembayaran'));
        expect(getPaymentStatusLabel('failed'), equals('Gagal'));
        expect(getPaymentStatusLabel('expired'), equals('Kadaluarsa'));
      });

      test('returns original for unknown', () {
        expect(getPaymentStatusLabel('unknown'), equals('unknown'));
        expect(getPaymentStatusLabel(null), equals('-'));
      });
    });

    group('UserRoles', () {
      test('checks owner role', () {
        expect(UserRoles.isOwner('owner'), isTrue);
        expect(UserRoles.isOwner('OWNER'), isTrue);
        expect(UserRoles.isOwner('supplier'), isFalse);
        expect(UserRoles.isOwner(null), isFalse);
      });

      test('checks supplier role', () {
        expect(UserRoles.isSupplier('supplier'), isTrue);
        expect(UserRoles.isSupplier('SUPPLIER'), isTrue);
        expect(UserRoles.isSupplier('owner'), isFalse);
        expect(UserRoles.isSupplier(null), isFalse);
      });

      test('returns display names', () {
        expect(UserRoles.getDisplayName('owner'), equals('Owner'));
        expect(UserRoles.getDisplayName('supplier'), equals('Supplier'));
        expect(UserRoles.getDisplayName('unknown'), equals('Unknown'));
        expect(UserRoles.getDisplayName(null), equals('Unknown'));
      });
    });

    group('getString', () {
      test('returns string value from map', () {
        final map = {'key': 'value'};
        expect(getString(map, 'key'), equals('value'));
      });

      test('returns fallback for missing key', () {
        final map = {'key': 'value'};
        expect(
          getString(map, 'missing', fallback: 'fallback'),
          equals('fallback'),
        );
      });

      test('returns fallback for null value', () {
        final map = {'key': null};
        expect(getString(map, 'key', fallback: 'fallback'), equals('fallback'));
      });

      test('converts non-string values', () {
        final map = {'key': 123};
        expect(getString(map, 'key'), equals('123'));
      });
    });

    group('getBool', () {
      test('returns bool value from map', () {
        final map = {'key': true};
        expect(getBool(map, 'key'), isTrue);
      });

      test('parses string booleans', () {
        expect(getBool({'key': 'true'}, 'key'), isTrue);
        expect(getBool({'key': 'false'}, 'key'), isFalse);
      });

      test('parses numeric booleans', () {
        expect(getBool({'key': 1}, 'key'), isTrue);
        expect(getBool({'key': 0}, 'key'), isFalse);
      });

      test('returns fallback for missing/invalid', () {
        expect(getBool({}, 'missing', fallback: true), isTrue);
        expect(getBool({'key': 'invalid'}, 'key', fallback: false), isFalse);
      });
    });

    group('friendlyErrorMessage', () {
      test('returns generic message for null', () {
        expect(friendlyErrorMessage(null), contains('Terjadi kesalahan'));
      });

      test('maps SocketException to connectivity message', () {
        expect(
          friendlyErrorMessage(Exception('SocketException: no route')),
          contains('Periksa koneksi internet Anda'),
        );
      });

      test('maps TimeoutException to timeout message', () {
        expect(
          friendlyErrorMessage(Exception('TimeoutException: timed out')),
          contains('Waktu permintaan habis'),
        );
      });

      test('maps 401/403 to session-expired message', () {
        expect(
          friendlyErrorMessage(Exception('DioException: status code 401')),
          contains('Sesi Anda telah berakhir'),
        );
      });

      test('never exposes raw DioException dump', () {
        final raw =
            'DioException [bad response]: status code 500 with body: '
            'Internal Server Error at [http://api.example.com]';
        final msg = friendlyErrorMessage(Exception(raw));
        expect(msg, isNot(contains('Internal Server Error')));
        expect(msg, isNot(contains('http://api.example.com')));
        expect(msg, contains('Gagal memuat data'));
      });

      test('keeps short clean user-facing strings', () {
        expect(
          friendlyErrorMessage(Exception('Gagal memuat data.')),
          equals('Gagal memuat data.'),
        );
      });
    });
  });
}
