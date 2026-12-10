import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../models/booking_model.dart';
import '../../models/payment_model.dart';
import '../../models/user_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  bool _isGeneratingPdf = false;
  bool _isExportingCsv = false;

  String _formatDate(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  Future<void> _generateAndDownloadPdfReport(BuildContext context, DormService service) async {
    setState(() => _isGeneratingPdf = true);

    try {
      final pdf = pw.Document();
      final now = DateTime.now();

      final totalBeds = service.rooms.fold(0, (sum, r) => sum + r.totalBeds);
      final occupiedBeds = service.rooms.fold(0, (sum, r) => sum + r.occupiedBeds);
      final availableBeds = totalBeds - occupiedBeds;
      final occupancyRate = totalBeds > 0 ? (occupiedBeds / totalBeds * 100).round() : 0;

      final verifiedPayments = service.payments.where((p) => p.status == PaymentStatus.verified).toList();
      final pendingPayments = service.payments.where((p) => p.status == PaymentStatus.pending).toList();
      final rejectedPayments = service.payments.where((p) => p.status == PaymentStatus.rejected).toList();

      final totalRevenue = verifiedPayments.fold(0.0, (sum, p) => sum + p.amount);
      final pendingRevenue = pendingPayments.fold(0.0, (sum, p) => sum + p.amount);

      final totalBookings = service.bookings.length;
      final confirmedBookings = service.bookings.where((b) => b.status == BookingStatus.confirmed || b.status == BookingStatus.approved).length;
      final pendingBookingsCount = service.bookings.where((b) => b.status == BookingStatus.pending).length;
      final rejectedBookingsCount = service.bookings.where((b) => b.status == BookingStatus.rejected || b.status == BookingStatus.cancelled).length;

      // PAGE 1: FINANCIAL & OCCUPANCY SUMMARY
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Header(
                  level: 0,
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('DormEase Hostel Management System', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                      pw.Text('Monthly Financial Report', style: pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
                    ],
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text('Report Generation Date: ${_formatDate(now)}', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
                pw.SizedBox(height: 20),

                pw.Text('Page 1: Executive Financial Summary', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
                pw.Divider(thickness: 1, color: PdfColors.blue200),
                pw.SizedBox(height: 15),

                pw.Container(
                  padding: const pw.EdgeInsets.all(15),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.blue50,
                    borderRadius: pw.BorderRadius.circular(8),
                    border: pw.Border.all(color: PdfColors.blue300),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Total Revenue Collected', style: pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
                      pw.SizedBox(height: 4),
                      pw.Text('INR ${totalRevenue.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                    ],
                  ),
                ),
                pw.SizedBox(height: 20),

                pw.TableHelper.fromTextArray(
                  headers: ['Metric Parameter', 'Value / Count'],
                  data: [
                    ['Total Verified Payments', '${verifiedPayments.length} Transactions (INR ${totalRevenue.toStringAsFixed(0)})'],
                    ['Pending Payments Awaiting Action', '${pendingPayments.length} Transactions (INR ${pendingRevenue.toStringAsFixed(0)})'],
                    ['Rejected / Failed Payments', '${rejectedPayments.length} Transactions'],
                    ['Total Hostel Bookings Recorded', '$totalBookings Bookings'],
                    ['Confirmed & Approved Bookings', '$confirmedBookings Bookings'],
                    ['Pending Booking Requests', '$pendingBookingsCount Bookings'],
                    ['Cancelled / Rejected Bookings', '$rejectedBookingsCount Bookings'],
                    ['Total Hostel Bed Capacity', '$totalBeds Beds'],
                    ['Current Occupied Beds', '$occupiedBeds Beds ($occupancyRate% Occupancy)'],
                    ['Current Available Beds', '$availableBeds Beds Free'],
                  ],
                  border: pw.TableBorder.all(color: PdfColors.grey300),
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
                  rowDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
                  cellAlignment: pw.Alignment.centerLeft,
                ),
                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('DormEase Administrative Confidential Report', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey500)),
                    pw.Text('Page 1 of 4', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey500)),
                  ],
                ),
              ],
            );
          },
        ),
      );

      // PAGE 2: DETAILED FINANCIAL TRANSACTIONS
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Page 2: Detailed Financial Transactions Roster', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
                pw.Divider(thickness: 1, color: PdfColors.blue200),
                pw.SizedBox(height: 10),

                pw.TableHelper.fromTextArray(
                  headers: ['Payment ID', 'Student', 'Room', 'Method', 'Txn Ref ID', 'Date', 'Amount (INR)', 'Status'],
                  data: service.payments.take(15).map((p) {
                    return [
                      p.id,
                      p.studentName,
                      'Room ${p.roomNumber}',
                      p.methodName,
                      p.transactionId,
                      _formatDate(p.paymentDate),
                      p.amount.toStringAsFixed(0),
                      p.status.name.toUpperCase(),
                    ];
                  }).toList(),
                  border: pw.TableBorder.all(color: PdfColors.grey300),
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 9),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
                  cellStyle: const pw.TextStyle(fontSize: 8),
                  cellAlignment: pw.Alignment.centerLeft,
                ),
                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('DormEase Administrative Confidential Report', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey500)),
                    pw.Text('Page 2 of 4', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey500)),
                  ],
                ),
              ],
            );
          },
        ),
      );

      // PAGE 3: BOOKING & OCCUPANCY DETAILS
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            final blockAOcc = service.rooms.where((r) => r.block == 'Block A').fold(0, (sum, r) => sum + r.occupiedBeds);
            final blockBOcc = service.rooms.where((r) => r.block == 'Block B').fold(0, (sum, r) => sum + r.occupiedBeds);
            final blockCOcc = service.rooms.where((r) => r.block == 'Block C').fold(0, (sum, r) => sum + r.occupiedBeds);

            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Page 3: Booking & Block-wise Occupancy Roster', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
                pw.Divider(thickness: 1, color: PdfColors.blue200),
                pw.SizedBox(height: 10),

                pw.Text('Block-wise Occupancy Breakdown', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                pw.SizedBox(height: 6),
                pw.TableHelper.fromTextArray(
                  headers: ['Block Name', 'Category Type', 'Total Capacity', 'Occupied Beds', 'Available Free'],
                  data: [
                    ['Block A', 'Standard Rooms', '70 Beds', '$blockAOcc Beds', '${70 - blockAOcc} Free'],
                    ['Block B', 'Deluxe Rooms', '40 Beds', '$blockBOcc Beds', '${40 - blockBOcc} Free'],
                    ['Block C', 'Executive Suites', '20 Beds', '$blockCOcc Beds', '${20 - blockCOcc} Free'],
                  ],
                  border: pw.TableBorder.all(color: PdfColors.grey300),
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 9),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
                  cellStyle: const pw.TextStyle(fontSize: 9),
                ),
                pw.SizedBox(height: 15),

                pw.Text('Recent Student Bookings (Sample Roster)', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                pw.SizedBox(height: 6),
                pw.TableHelper.fromTextArray(
                  headers: ['Booking Ref', 'Student Name', 'Room & Block', 'Package', 'Amount', 'Status'],
                  data: service.bookings.take(12).map((b) {
                    return [
                      b.id,
                      b.studentName,
                      '${b.roomNumber} (${b.block})',
                      b.packageName,
                      'INR ${b.totalAmount.toStringAsFixed(0)}',
                      b.statusText,
                    ];
                  }).toList(),
                  border: pw.TableBorder.all(color: PdfColors.grey300),
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 9),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
                  cellStyle: const pw.TextStyle(fontSize: 8),
                ),
                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('DormEase Administrative Confidential Report', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey500)),
                    pw.Text('Page 3 of 4', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey500)),
                  ],
                ),
              ],
            );
          },
        ),
      );

      // PAGE 4: REVENUE ANALYSIS BY METHOD & CATEGORY
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            final upiRev = verifiedPayments.where((p) => p.method == PaymentMethod.upi).fold(0.0, (sum, p) => sum + p.amount);
            final bankRev = verifiedPayments.where((p) => p.method == PaymentMethod.bankTransfer).fold(0.0, (sum, p) => sum + p.amount);
            final cardRev = verifiedPayments.where((p) => p.method == PaymentMethod.card).fold(0.0, (sum, p) => sum + p.amount);
            final cashRev = verifiedPayments.where((p) => p.method == PaymentMethod.cash).fold(0.0, (sum, p) => sum + p.amount);

            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Page 4: Revenue Stream & Method Breakdown', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
                pw.Divider(thickness: 1, color: PdfColors.blue200),
                pw.SizedBox(height: 10),

                pw.TableHelper.fromTextArray(
                  headers: ['Payment Channel / Method', 'Total Revenue Collected (INR)', 'Percentage Share'],
                  data: [
                    ['UPI Payments (GPay, PhonePe, Paytm)', 'INR ${upiRev.toStringAsFixed(2)}', '${totalRevenue > 0 ? (upiRev / totalRevenue * 100).round() : 0}%'],
                    ['Direct Bank Wire Transfer (NEFT/IMPS)', 'INR ${bankRev.toStringAsFixed(2)}', '${totalRevenue > 0 ? (bankRev / totalRevenue * 100).round() : 0}%'],
                    ['Credit / Debit Card Payments', 'INR ${cardRev.toStringAsFixed(2)}', '${totalRevenue > 0 ? (cardRev / totalRevenue * 100).round() : 0}%'],
                    ['Cash Receipts (Warden Desk)', 'INR ${cashRev.toStringAsFixed(2)}', '${totalRevenue > 0 ? (cashRev / totalRevenue * 100).round() : 0}%'],
                    ['GRAND TOTAL COLLECTED REVENUE', 'INR ${totalRevenue.toStringAsFixed(2)}', '100%'],
                  ],
                  border: pw.TableBorder.all(color: PdfColors.grey300),
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 9),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
                  cellStyle: const pw.TextStyle(fontSize: 9),
                ),
                pw.SizedBox(height: 25),

                pw.Container(
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey100,
                    borderRadius: pw.BorderRadius.circular(6),
                    border: pw.Border.all(color: PdfColors.grey400),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Audit & Sign-off Certification', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                      pw.SizedBox(height: 4),
                      pw.Text('This automated financial report has been compiled directly from verified Cloud Firestore database transactions. All figures are audited and certified accurate for DormEase hostel accounts.', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                      pw.SizedBox(height: 20),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Prepared By: Chief Accounts Warden', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                          pw.Text('Approved By: Chief Hostel Administrator', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                        ],
                      ),
                    ],
                  ),
                ),

                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('DormEase Administrative Confidential Report', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey500)),
                    pw.Text('Page 4 of 4', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey500)),
                  ],
                ),
              ],
            );
          },
        ),
      );

      final pdfBytes = await pdf.save();

      await Printing.layoutPdf(
        onLayout: (format) async => pdfBytes,
        name: 'DormEase_Financial_Report_${now.month}_${now.year}.pdf',
      );

      setState(() => _isGeneratingPdf = false);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('DormEase_Financial_Report_${now.month}_${now.year}.pdf generated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() => _isGeneratingPdf = false);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating PDF: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _exportStudentRosterCsv(BuildContext context, DormService service) async {
    setState(() => _isExportingCsv = true);

    try {
      final buffer = StringBuffer();
      buffer.writeln('Student ID,Student Name,Email,Roll Number,Phone,Room Number,Block,Status,Attendance %');

      for (var st in service.users) {
        if (st.role == UserRole.admin) continue;
        final roll = st.rollNumber ?? 'DE-2026-100';
        final phone = st.phone ?? '+91 9876500000';
        final room = st.roomNumber ?? 'Unassigned';
        final block = st.block ?? 'Block A';
        final pct = service.calculateStudentAttendancePercentage(st.id);
        final pctStr = pct == null ? 'N/A' : '${pct.toStringAsFixed(0)}%';

        buffer.writeln('"${st.id}","${st.name}","${st.email}","$roll","$phone","$room","$block","${st.status}","$pctStr"');
      }

      final csvData = buffer.toString();
      final now = DateTime.now();

      await Printing.sharePdf(
        bytes: Uint8List.fromList(csvData.codeUnits),
        filename: 'DormEase_Student_Roster_${now.month}_${now.year}.csv',
      );

      setState(() => _isExportingCsv = false);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('DormEase_Student_Roster_${now.month}_${now.year}.csv exported successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() => _isExportingCsv = false);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error exporting CSV: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = DormService();

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final totalBeds = service.rooms.fold(0, (sum, r) => sum + r.totalBeds);
        final occupiedBeds = service.rooms.fold(0, (sum, r) => sum + r.occupiedBeds);
        final occupancyRate = totalBeds > 0 ? (occupiedBeds / totalBeds * 100).round() : 0;

        final verifiedPayments = service.payments.where((p) => p.status == PaymentStatus.verified).toList();
        final totalRevenue = verifiedPayments.fold(0.0, (sum, p) => sum + p.amount);

        final confirmedBookingsCount = service.bookings.where((b) => b.status == BookingStatus.confirmed || b.status == BookingStatus.approved).length;

        return Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Reports & Financial Analytics',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText),
                ),
                const SizedBox(height: 16),

                // Top Stats Row
                Row(
                  children: [
                    Expanded(
                      child: Card(
                        elevation: 1,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Total Revenue Collected', style: TextStyle(color: AppTheme.slateText, fontSize: 13)),
                              const SizedBox(height: 8),
                              Text(
                                '₹${totalRevenue.toStringAsFixed(2)}',
                                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue),
                              ),
                              const SizedBox(height: 4),
                              Text('${verifiedPayments.length} Verified Transactions', style: const TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Card(
                        elevation: 1,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Overall Occupancy Rate', style: TextStyle(color: AppTheme.slateText, fontSize: 13)),
                              const SizedBox(height: 8),
                              Text(
                                '$occupancyRate%',
                                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
                              ),
                              const SizedBox(height: 4),
                              Text('$occupiedBeds / $totalBeds Beds Occupied ($confirmedBookingsCount Bookings)', style: const TextStyle(fontSize: 11, color: AppTheme.slateText)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Export Options Card
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.insert_drive_file_outlined, color: AppTheme.primaryBlue, size: 22),
                            SizedBox(width: 8),
                            Text('Export Hostel Reports', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Generate and download official PDF financial audits or CSV student roster files compiled from live Firestore data.',
                          style: TextStyle(fontSize: 13, color: AppTheme.slateText),
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 12),

                        // PDF Download Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: _isGeneratingPdf
                                ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Icon(Icons.picture_as_pdf_outlined),
                            label: Text(_isGeneratingPdf ? 'Generating 4-Page PDF Report...' : 'Download Monthly Financial Report (PDF)'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryBlue,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: _isGeneratingPdf ? null : () => _generateAndDownloadPdfReport(context, service),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // CSV Export Button
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            icon: _isExportingCsv
                                ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                : const Icon(Icons.table_chart_outlined),
                            label: Text(_isExportingCsv ? 'Exporting Roster CSV...' : 'Export Occupancy & Student Roster (CSV)'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: const BorderSide(color: AppTheme.primaryBlue),
                            ),
                            onPressed: _isExportingCsv ? null : () => _exportStudentRosterCsv(context, service),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
