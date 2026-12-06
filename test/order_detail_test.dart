import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suplain_application/features/owner/orders/pages/owner_order_detail_page.dart';

void main() {
  testWidgets(
    'Owner Order Detail renders backend-shaped data without crashing',
    (WidgetTester tester) async {
      // One pump per frame; network calls from initState settle between pumps
      // and the skeleton stops once the first load attempt finishes.
      await tester.pumpWidget(
        const MaterialApp(home: OwnerOrderDetailPage(orderId: '1')),
      );

      // Seed the state with the shapes the API returns: order items carry no
      // image fields, and the supplier name is resolved via user_id match.
      final state = tester.state(find.byType(OwnerOrderDetailPage)) as dynamic;
      state.order = {
        'id': 1,
        'order_number': 'PO-000001',
        'supplier_id': 'uuid-supplier',
        'buyer_id': 'uuid-buyer',
        'status': 'pending',
        'total_price': 75000,
        'notes': 'Kirim cepat ya',
        'ordered_at': '2026-01-15T10:30:00.000Z',
      };
      state.orderItems = [
        {
          'id': 1,
          'product_code': 'PR-000001',
          'product_name': 'Beras Premium',
          'unit_name': 'Kilogram',
          'unit_price': 15000,
          'quantity': 5.0,
          'subtotal': 75000,
        },
      ];
      state.isLoading = false;
      state.errorMessage = null;
      state.currentUserRole = 'owner';
      state.businessProfiles = [
        {
          'id': 'uuid-profile',
          'user_id': 'uuid-supplier',
          'business_name': 'Beras Jaya Abadi',
          'business_phone': '081234567891',
        },
      ];
      state.setState(() {});
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('PO-000001'), findsOneWidget);
      expect(find.text('Beras Jaya Abadi'), findsOneWidget);
      expect(find.text('Kirim cepat ya'), findsOneWidget);
      expect(find.text('Rp 75.000'), findsWidgets);
      expect(find.text('Beras Premium'), findsOneWidget);
      expect(find.text('1 · 5 total'), findsOneWidget);
    },
  );

  testWidgets(
    'Owner Order Detail renders numeric-string values without crashing',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: OwnerOrderDetailPage(orderId: '1')),
      );

      final state = tester.state(find.byType(OwnerOrderDetailPage)) as dynamic;
      state.order = {
        'id': 1,
        'order_number': 'PO-000002',
        'supplier_id': 'uuid-supplier',
        'status': 'confirmed',
        'total_price': '150000',
        'ordered_at': '2026-01-16T09:00:00.000Z',
      };
      state.orderItems = [
        {
          'id': 1,
          'product_code': 'PR-000002',
          'product_name': 'Gula Pasir',
          'unit_name': 'Kilogram',
          'unit_price': '50000',
          'quantity': '3.000',
          'subtotal': '150000',
        },
      ];
      state.isLoading = false;
      state.errorMessage = null;
      state.currentUserRole = 'supplier';
      state.setState(() {});
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('PO-000002'), findsOneWidget);
      expect(find.text('Gula Pasir'), findsOneWidget);
      expect(find.text('Rp 150.000'), findsWidgets);
      expect(find.text('1 · 3 total'), findsOneWidget);
    },
  );
}
