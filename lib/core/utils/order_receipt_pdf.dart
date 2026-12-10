import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class OrderReceiptPdf {
  OrderReceiptPdf._();

  static const PdfColor _primary = PdfColor.fromInt(0xFF075E54);
  static const PdfColor _secondary = PdfColor.fromInt(0xFF64716C);
  static const PdfColor _background = PdfColor.fromInt(0xFFF7F9F7);
  static const PdfColor _border = PdfColor.fromInt(0xFFDCE5E0);
  static const PdfColor _text = PdfColor.fromInt(0xFF26332F);

  static Future<Uint8List> generate({
    required Map<String, dynamic> order,
    required List<Map<String, dynamic>> orderItems,
    Map<String, dynamic>? supplier,
    Map<String, dynamic>? payment,
    String? indonesianDescription,
    String? englishDescription,
  }) async {
    final pdf = pw.Document();

    final supplierData = supplier ?? <String, dynamic>{};
    final paymentData = payment ?? <String, dynamic>{};

    final orderId = _getValue(order, [
      'order_number',
      'order_code',
      'order_id',
      'id',
    ]);

    final orderDate = _formatDate(
      _getValue(order, ['order_date', 'ordered_at', 'created_at', 'createdAt']),
    );

    final ownerName = _getNestedValue(
      order,
      ['owner', 'business_owner', 'buyer'],
      ['name', 'business_name'],
    );

    final supplierName = _getValue(supplierData, ['business_name', 'name']);

    final supplierPhone = _getValue(supplierData, ['business_phone', 'phone']);

    final supplierEmail = _getValue(supplierData, ['business_email', 'email']);

    final supplierAddress = _getValue(supplierData, [
      'business_address',
      'address',
    ]);

    final orderStatus = _getValue(order, ['order_status', 'status']);

    final paymentStatus = _getValue(paymentData, ['payment_status', 'status']);

    final paymentMethod = _getValue(paymentData, [
      'payment_method',
      'payment_type',
    ]);

    final paymentReference = _getValue(paymentData, [
      'reference',
      'transaction_id',
      'payment_reference',
    ]);

    final paidDate = _formatDate(_getValue(paymentData, ['paid_at']));

    final paymentAmount = _toDouble(
      _getValue(paymentData, ['amount', 'total', 'total_price']),
    );

    final productSubtotal = orderItems.fold<double>(0, (sum, item) {
      final quantity = _toDouble(_getValue(item, ['quantity']));

      final unitPrice = _toDouble(_getValue(item, ['unit_price', 'price']));

      final itemSubtotal = _toDouble(_getValue(item, ['subtotal']));

      return sum + (itemSubtotal > 0 ? itemSubtotal : quantity * unitPrice);
    });

    final orderSubtotal = _toDouble(
      _getValue(order, ['subtotal', 'sub_total']),
    );

    final subtotal = orderSubtotal > 0 ? orderSubtotal : productSubtotal;

    final shippingValue = _getOptionalValue(order, [
      'shipping_cost',
      'delivery_fee',
    ]);

    final shippingCost = shippingValue == null
        ? null
        : _toDouble(shippingValue);

    final totalValue = _getOptionalValue(order, [
      'total_price',
      'total_amount',
      'total',
      'grand_total',
    ]);

    final total = totalValue != null
        ? _toDouble(totalValue)
        : subtotal + (shippingCost ?? 0);

    // HALAMAN 1: ORDER RECEIPT
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        header: (context) => _buildHeader(),
        footer: (context) => _buildFooter(context),
        build: (context) => [
          pw.SizedBox(height: 20),

          pw.Text(
            'ORDER RECEIPT',
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
              color: _primary,
            ),
          ),

          pw.SizedBox(height: 5),

          pw.Text(
            'Your Business Supplies, Made Easier',
            style: const pw.TextStyle(fontSize: 9, color: _secondary),
          ),

          pw.SizedBox(height: 20),

          _buildOrderIdentity(orderId: orderId, orderDate: orderDate),

          pw.SizedBox(height: 22),

          _buildSectionTitle('ORDER INFORMATION'),

          _buildInformationTable([
            ['Order ID', orderId],
            ['Order Date', orderDate],
            ['Business Owner', ownerName],
            ['Supplier', supplierName],
            ['Supplier Phone', supplierPhone],
            ['Supplier Email', supplierEmail],
            ['Supplier Address', supplierAddress],
            ['Order Status', orderStatus],
            ['Payment Status', paymentStatus],
            ['Payment Method', paymentMethod],
            if (paidDate != '-') ['Payment Date', paidDate],
            if (paymentReference != '-')
              ['Payment Reference', paymentReference],
          ]),

          pw.SizedBox(height: 22),

          _buildSectionTitle('PRODUCT DETAILS (${orderItems.length} ITEMS)'),

          if (orderItems.isEmpty)
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: _border),
              ),
              child: pw.Text(
                'No product details available.',
                style: const pw.TextStyle(fontSize: 9, color: _secondary),
              ),
            )
          else
            _buildProductTable(orderItems),

          pw.SizedBox(height: 18),

          _buildPaymentSummary(
            subtotal: subtotal,
            shippingCost: shippingCost,
            total: total,
            paymentAmount: paymentAmount,
          ),

          pw.SizedBox(height: 28),

          _buildNotice(),
        ],
      ),
    );

    // HALAMAN 2: ORDER DESCRIPTION
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(42),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'ORDER DESCRIPTION',
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
                color: _primary,
              ),
            ),

            pw.SizedBox(height: 8),

            pw.Text(
              'Suplain Order Documentation',
              style: const pw.TextStyle(fontSize: 10, color: _secondary),
            ),

            pw.SizedBox(height: 28),

            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(18),
              decoration: pw.BoxDecoration(
                color: _background,
                borderRadius: pw.BorderRadius.circular(8),
                border: pw.Border.all(color: _border),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Penjelasan Pemesanan',
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      color: _primary,
                    ),
                  ),

                  pw.SizedBox(height: 12),

                  pw.Text(
                    indonesianDescription ??
                        'Dokumen ini merupakan bukti pemesanan '
                            'yang diterbitkan melalui platform Suplain. '
                            'Informasi di dalam dokumen ini mencakup '
                            'identitas pesanan, informasi pemilik UMKM '
                            'dan pemasok, seluruh detail produk yang '
                            'dipesan, jumlah pemesanan, rincian biaya, '
                            'serta status pesanan dan pembayaran. '
                            'Simpan dokumen ini sebagai referensi '
                            'untuk keperluan administrasi atau '
                            'konfirmasi transaksi.',
                    textAlign: pw.TextAlign.justify,
                    style: const pw.TextStyle(
                      fontSize: 10,
                      lineSpacing: 5,
                      color: _text,
                    ),
                  ),

                  pw.SizedBox(height: 28),

                  pw.Text(
                    'Order Description',
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      color: _primary,
                    ),
                  ),

                  pw.SizedBox(height: 12),

                  pw.Text(
                    englishDescription ??
                        'This document serves as an order receipt '
                            'generated through the Suplain platform. '
                            'It contains the order identification, '
                            'business owner and supplier information, '
                            'all ordered product details, quantities, '
                            'payment breakdown, and the current order '
                            'and payment status. This document can be '
                            'kept as a reference for administrative '
                            'purposes and transaction verification.',
                    textAlign: pw.TextAlign.justify,
                    style: const pw.TextStyle(
                      fontSize: 10,
                      lineSpacing: 5,
                      color: _text,
                    ),
                  ),
                ],
              ),
            ),

            pw.Spacer(),

            pw.Divider(color: _border),

            pw.SizedBox(height: 8),

            pw.Center(
              child: pw.Text(
                'Suplain - Your Business Supplies, Made Easier',
                style: const pw.TextStyle(fontSize: 9, color: _secondary),
              ),
            ),
          ],
        ),
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildHeader() {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: _border, width: 1)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'SUPLAIN',
            style: pw.TextStyle(
              fontSize: 15,
              fontWeight: pw.FontWeight.bold,
              color: _primary,
            ),
          ),
          pw.Text(
            'ORDER DOCUMENT',
            style: const pw.TextStyle(fontSize: 8, color: _secondary),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter(pw.Context context) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      padding: const pw.EdgeInsets.only(top: 10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: _border, width: 1)),
      ),
      child: pw.Text(
        'Page ${context.pageNumber} of ${context.pagesCount}',
        style: const pw.TextStyle(fontSize: 8, color: _secondary),
      ),
    );
  }

  static pw.Widget _buildOrderIdentity({
    required String orderId,
    required String orderDate,
  }) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: _background,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: _border),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'ORDER NUMBER',
            style: const pw.TextStyle(fontSize: 8, color: _secondary),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            orderId,
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: _primary,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'Order Date: $orderDate',
            style: const pw.TextStyle(fontSize: 9, color: _text),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSectionTitle(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Text(
        title,
        style: pw.TextStyle(
          fontSize: 11,
          fontWeight: pw.FontWeight.bold,
          color: _primary,
        ),
      ),
    );
  }

  static pw.Widget _buildInformationTable(List<List<String>> rows) {
    return pw.Table(
      columnWidths: {
        0: const pw.FlexColumnWidth(1.2),
        1: const pw.FlexColumnWidth(2),
      },
      border: pw.TableBorder.all(color: _border, width: 0.5),
      children: rows.map((row) {
        return pw.TableRow(
          children: [_tableCell(row[0], bold: true), _tableCell(row[1])],
        );
      }).toList(),
    );
  }

  static pw.Widget _buildProductTable(List<Map<String, dynamic>> items) {
    return pw.Table(
      border: pw.TableBorder.all(color: _border, width: 0.5),
      columnWidths: {
        0: const pw.FlexColumnWidth(2.2),
        1: const pw.FlexColumnWidth(1.1),
        2: const pw.FlexColumnWidth(1.4),
        3: const pw.FlexColumnWidth(1.4),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: _background),
          children: [
            _tableCell('Product', bold: true),
            _tableCell('Quantity', bold: true),
            _tableCell('Unit Price', bold: true),
            _tableCell('Subtotal', bold: true),
          ],
        ),

        ...items.map((item) {
          final productName =
              _getNestedValue(item, ['product'], ['product_name', 'name']) ==
                  '-'
              ? _getValue(item, ['product_name', 'name'])
              : _getNestedValue(item, ['product'], ['product_name', 'name']);

          final productCode = _getValue(item, ['product_code', 'code']);

          final quantity = _getValue(item, ['quantity']);

          final unit = _getValue(item, ['unit_name', 'unit', 'product_unit']);

          final unitPrice = _toDouble(_getValue(item, ['unit_price', 'price']));

          final itemSubtotal = _getOptionalValue(item, ['subtotal']);

          final subtotal = itemSubtotal != null
              ? _toDouble(itemSubtotal)
              : unitPrice * _toDouble(quantity);

          final productLabel = productCode == '-'
              ? productName
              : '$productName\n$productCode';

          final quantityLabel = unit == '-' ? quantity : '$quantity $unit';

          return pw.TableRow(
            children: [
              _tableCell(productLabel),
              _tableCell(quantityLabel),
              _tableCell(_formatRupiah(unitPrice)),
              _tableCell(_formatRupiah(subtotal)),
            ],
          );
        }),
      ],
    );
  }

  static String _formatRupiah(double value) {
    final amount = value.round().toString();

    final formatted = amount.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );

    return 'Rp $formatted';
  }

  static pw.Widget _tableCell(String value, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(9),
      child: pw.Text(
        value.isEmpty ? '-' : value,
        style: pw.TextStyle(
          fontSize: 8,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: _text,
        ),
      ),
    );
  }

  static pw.Widget _buildPaymentSummary({
    required double subtotal,
    required double? shippingCost,
    required double total,
    required double paymentAmount,
  }) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      child: pw.Container(
        width: 230,
        child: pw.Column(
          children: [
            _summaryRow('Subtotal', subtotal),

            if (shippingCost != null) ...[
              pw.SizedBox(height: 8),
              _summaryRow('Shipping Cost', shippingCost),
            ],

            pw.SizedBox(height: 10),

            pw.Divider(color: _border),

            pw.SizedBox(height: 5),

            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'TOTAL',
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                    color: _primary,
                  ),
                ),
                pw.Text(
                  _formatRupiah(total),
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: _primary,
                  ),
                ),
              ],
            ),

            if (paymentAmount > 0) ...[
              pw.SizedBox(height: 8),
              _summaryRow('Payment Amount', paymentAmount),
            ],
          ],
        ),
      ),
    );
  }

  static pw.Widget _summaryRow(String label, double amount) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 9, color: _secondary),
        ),
        pw.Text(
          _formatRupiah(amount),
          style: const pw.TextStyle(fontSize: 9, color: _text),
        ),
      ],
    );
  }

  static pw.Widget _buildNotice() {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _border),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Text(
        'This document is generated electronically by Suplain. '
        'Please keep this receipt as your order record.',
        textAlign: pw.TextAlign.center,
        style: const pw.TextStyle(fontSize: 8, color: _secondary),
      ),
    );
  }

  static String _getValue(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }

    return '-';
  }

  static String? _getOptionalValue(
    Map<String, dynamic> data,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = data[key];

      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }

    return null;
  }

  static String _getNestedValue(
    Map<String, dynamic> data,
    List<String> parentKeys,
    List<String> childKeys,
  ) {
    for (final parentKey in parentKeys) {
      final parent = data[parentKey];

      if (parent is Map) {
        for (final childKey in childKeys) {
          final value = parent[childKey];

          if (value != null && value.toString().trim().isNotEmpty) {
            return value.toString();
          }
        }
      }
    }

    return _getValue(data, childKeys);
  }

  static double _toDouble(String value) {
    if (value == '-') return 0;

    final cleaned = value.replaceAll('Rp', '').replaceAll(' ', '').trim();

    final directValue = double.tryParse(cleaned);
    if (directValue != null) return directValue;

    final normalized = cleaned.replaceAll('.', '').replaceAll(',', '.');

    return double.tryParse(normalized) ?? 0;
  }

  static String _formatDate(String value) {
    if (value == '-') return '-';

    final date = DateTime.tryParse(value);

    if (date == null) return value;

    final localDate = date.toLocal();

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${localDate.day} '
        '${months[localDate.month - 1]} '
        '${localDate.year}';
  }
}
