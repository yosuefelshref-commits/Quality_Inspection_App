// lib/features/dashboard/services/dashboard_pdf_export_service.dart

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../data/dashboard_repository.dart';

class DashboardPdfExportService {
  static Future<void> exportAnalyticsReport({
    required DashboardStats stats,
    required TimeframeFilter
    timeframe, // Explicitly use TimeframeFilter enum type
  }) async {
    final pdf = pw.Document();

    final formattedDate = DateTime.now().toString().split('.')[0];
    final diffPrefix = stats.defectsAverageDiffPercent > 0 ? '+' : '';
    final diffText =
        '$diffPrefix${stats.defectsAverageDiffPercent.toStringAsFixed(0)}% from avg';

    // Access enum string representation using .name
    final timeframeLabel = timeframe.name.toUpperCase();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'QUALITY CONTROL ANALYTICS REPORT',
                          style: pw.TextStyle(
                            fontSize: 18,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Timeframe: $timeframeLabel',
                          style: const pw.TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                    pw.Text(
                      'Generated: $formattedDate',
                      style: const pw.TextStyle(
                        fontSize: 10,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 16),
                pw.Divider(thickness: 1, color: PdfColors.grey400),
                pw.SizedBox(height: 16),

                // Quality Index Banner
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.blue900,
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'Facility Quality Index',
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.white,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            'Overall production quality status based on current threshold.',
                            style: const pw.TextStyle(
                              fontSize: 10,
                              color: PdfColors.grey300,
                            ),
                          ),
                        ],
                      ),
                      pw.Text(
                        '${stats.qualityIndex}/100',
                        style: pw.TextStyle(
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                pw.SizedBox(height: 20),

                // Key Metrics
                pw.Text(
                  'Key Performance Metrics',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMetricBox(
                      title: 'Total Defects',
                      value: '${stats.defectsToday}',
                      subtext: diffText,
                    ),
                    _buildMetricBox(
                      title: 'Total Inspected',
                      value: '${stats.totalInspected}',
                      subtext:
                          'Yield: ${stats.yieldPercentage.toStringAsFixed(1)}%',
                    ),
                    _buildMetricBox(
                      title: 'Top Defect',
                      value: stats.topDefectName ?? 'None',
                      subtext:
                          '${stats.topDefectOccurrencePercent.toStringAsFixed(0)}% of rejects',
                    ),
                  ],
                ),

                pw.SizedBox(height: 24),

                // Line Performance Table
                pw.Text(
                  'Production Line Rankings & Performance',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),

                pw.TableHelper.fromTextArray(
                  headers: [
                    'Rank',
                    'Production Line',
                    'Category',
                    'Inspections',
                  ],
                  data: stats.linePerformances.asMap().entries.map((entry) {
                    final rank = entry.key + 1;
                    final item = entry.value;
                    return [
                      '#$rank',
                      item.lineName,
                      item.subCategory,
                      '${item.totalInspected}',
                    ];
                  }).toList(),
                  headerStyle: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                  headerDecoration: const pw.BoxDecoration(
                    color: PdfColors.blue800,
                  ),
                  cellAlignment: pw.Alignment.centerLeft,
                  rowDecoration: const pw.BoxDecoration(
                    border: pw.Border(
                      bottom: pw.BorderSide(
                        color: PdfColors.grey300,
                        width: 0.5,
                      ),
                    ),
                  ),
                ),

                pw.Spacer(),

                // Footer
                pw.Divider(thickness: 0.5, color: PdfColors.grey400),
                pw.SizedBox(height: 4),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Quality Inspection Manager System',
                      style: const pw.TextStyle(
                        fontSize: 9,
                        color: PdfColors.grey600,
                      ),
                    ),
                    pw.Text(
                      'Page 1 of 1',
                      style: const pw.TextStyle(
                        fontSize: 9,
                        color: PdfColors.grey600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Analytics_Report_$formattedDate.pdf',
    );
  }

  static pw.Widget _buildMetricBox({
    required String title,
    required String value,
    required String subtext,
  }) {
    return pw.Container(
      width: 160,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(8),
        color: PdfColors.grey100,
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            subtext,
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ],
      ),
    );
  }
}
