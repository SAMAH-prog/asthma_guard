import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:asthmaguard2/providers/prediction_provider.dart';
import 'package:intl/intl.dart';

class PdfExportService {
  static Future<void> generateAndSharePdf({
    required String patientName,
    required String languageCode, // 'en', 'fr', 'ar'
  }) async {
    final pdf = pw.Document();

    // Load fonts - Cairo supports Arabic and Latin characters beautifully
    final regularFont = await PdfGoogleFonts.cairoRegular();
    final boldFont = await PdfGoogleFonts.cairoBold();

    final isRtl = languageCode == 'ar';

    // Translations
    final Map<String, String> t;
    if (languageCode == 'ar') {
      t = {
        'title': 'تقرير طبي - AsthmaGuard',
        'patient': 'المريض:',
        'date': 'تاريخ التقرير:',
        'historyTitle': 'سجل التوقعات (آخر 90 يوم)',
        'colDate': 'التاريخ',
        'colOverallRisk': 'الخطر العام',
        'colImminent': 'أزمة محتملة',
        'colLongTerm': 'الخطر طويل الأمد',
        'colEnv': 'عوامل بيئية',
        'riskLow': 'منخفض',
        'riskMedium': 'متوسط',
        'riskHigh': 'مرتفع',
        'riskCritical': 'حرج',
      };
    } else if (languageCode == 'fr') {
      t = {
        'title': 'Rapport Médical - AsthmaGuard',
        'patient': 'Patient:',
        'date': 'Date du rapport:',
        'historyTitle': 'Historique des prédictions (90 derniers jours)',
        'colDate': 'Date',
        'colOverallRisk': 'Risque Global',
        'colImminent': 'Crise Imminente',
        'colLongTerm': 'Risque à Long Terme',
        'colEnv': 'Facteurs Environnementaux',
        'riskLow': 'Faible',
        'riskMedium': 'Moyen',
        'riskHigh': 'Élevé',
        'riskCritical': 'Critique',
      };
    } else {
      t = {
        'title': 'Medical Report - AsthmaGuard',
        'patient': 'Patient:',
        'date': 'Report Date:',
        'historyTitle': 'Prediction History (Last 90 Days)',
        'colDate': 'Date',
        'colOverallRisk': 'Overall Risk',
        'colImminent': 'Imminent Crisis',
        'colLongTerm': 'Long Term Risk',
        'colEnv': 'Environmental Factors',
        'riskLow': 'Low',
        'riskMedium': 'Medium',
        'riskHigh': 'High',
        'riskCritical': 'Critical',
      };
    }

    // Generate Mock Data (Last 90 Days)
    final history = _generateMockHistory();

    String translateRisk(RiskLevel r) {
      if (r == RiskLevel.faible) return t['riskLow']!;
      if (r == RiskLevel.moyen) return t['riskMedium']!;
      if (r == RiskLevel.eleve) return t['riskHigh']!;
      return t['riskCritical']!;
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: isRtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        theme: pw.ThemeData.withFont(
          base: regularFont,
          bold: boldFont,
        ),
        build: (pw.Context context) {
          return [
            // Header
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    t['title']!, 
                    style: pw.TextStyle(
                      fontSize: 24, 
                      fontWeight: pw.FontWeight.bold, 
                      color: PdfColors.blue800
                    )
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),
            
            // Patient Info
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: const pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    children: [
                      pw.Text(t['patient']!, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                      pw.SizedBox(width: 8),
                      pw.Text(patientName, style: const pw.TextStyle(fontSize: 14)),
                    ]
                  ),
                  pw.SizedBox(height: 6),
                  pw.Row(
                    children: [
                      pw.Text(t['date']!, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                      pw.SizedBox(width: 8),
                      pw.Text(DateFormat('yyyy-MM-dd').format(DateTime.now()), style: const pw.TextStyle(fontSize: 14)),
                    ]
                  ),
                ],
              )
            ),
            pw.SizedBox(height: 30),

            // History Title
            pw.Text(
              t['historyTitle']!, 
              style: pw.TextStyle(
                fontSize: 18, 
                fontWeight: pw.FontWeight.bold, 
                color: PdfColors.blueGrey800
              )
            ),
            pw.SizedBox(height: 10),

            // Table
            pw.TableHelper.fromTextArray(
              headers: [
                t['colDate']!,
                t['colOverallRisk']!,
                t['colImminent']!,
                t['colLongTerm']!,
                t['colEnv']!
              ],
              data: history.map((e) {
                return [
                  DateFormat('yyyy-MM-dd').format(e.timestamp),
                  translateRisk(e.overallRisk),
                  '${(e.imminentProbability * 100).toStringAsFixed(1)}%',
                  '${e.longTermRisk.toStringAsFixed(1)}%',
                  translateRisk(e.environmentalRisk),
                ];
              }).toList(),
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.blueGrey600,
              ),
              cellHeight: 30,
              cellAlignments: {
                0: isRtl ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
                1: pw.Alignment.center,
                2: pw.Alignment.center,
                3: pw.Alignment.center,
                4: pw.Alignment.center,
              },
            ),
          ];
        },
      ),
    );

    // Share PDF
    await Printing.sharePdf(bytes: await pdf.save(), filename: 'asthmaguard_medical_report.pdf');
  }

  static List<CombinedPrediction> _generateMockHistory() {
    final List<CombinedPrediction> list = [];
    final now = DateTime.now();
    for (int i = 0; i < 90; i++) {
      // Create some variation for mock data
      double longTerm = 30.0 + (i % 50);
      double imminent = 0.1 + ((i % 20) / 100);
      RiskLevel env = i % 7 == 0 
          ? RiskLevel.eleve 
          : (i % 3 == 0 ? RiskLevel.moyen : RiskLevel.faible);
      
      list.add(CombinedPrediction(
        longTermRisk: longTerm,
        imminentProbability: imminent,
        environmentalRisk: env,
        topFactors: 'Pollution, Pollen',
        timestamp: now.subtract(Duration(days: i)),
      ));
    }
    return list;
  }
}
