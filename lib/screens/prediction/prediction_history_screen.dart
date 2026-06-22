import 'package:flutter/material.dart';
import 'package:asthmaguard2/generated/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:asthmaguard2/api/report_api.dart';
import 'package:asthmaguard2/api/api_client.dart';

class PredictionHistoryScreen extends StatelessWidget {
  const PredictionHistoryScreen({super.key});

  static const _tabTypes = ['longTerm', 'shortTerm', 'environmental'];

  static final List<Map<String, String>> _historyEntries = [
    {
      'date': '2026-05-20',
      'type': 'longTerm',
      'result': 'Moderate risk',
      'risk': 'Medium',
    },
    {
      'date': '2026-05-18',
      'type': 'shortTerm',
      'result': 'Low symptom risk',
      'risk': 'Low',
    },
    {
      'date': '2026-05-15',
      'type': 'environmental',
      'result': 'Air quality OK',
      'risk': 'Low',
    },
    {
      'date': '2026-05-12',
      'type': 'longTerm',
      'result': 'Stable trend',
      'risk': 'Medium',
    },
    {
      'date': '2026-05-10',
      'type': 'shortTerm',
      'result': 'Mild symptoms expected',
      'risk': 'Low',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // Initialisation de ReportApi (peut être injecté via Provider dans une application réelle)
    final ApiClient apiClient = ApiClient(
        baseUrl:
            'http://your-api-base-url.com'); // Remplacez par votre URL de base
    final ReportApi reportApi = ReportApi(apiClient);

    return DefaultTabController(
      length: _tabTypes.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.predictionHistory),
          bottom: TabBar(
            indicatorColor: theme.colorScheme.onPrimary,
            tabs: [
              Tab(text: l10n.longTerm),
              Tab(text: l10n.shortTerm),
              Tab(text: l10n.environmental),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.share),
              tooltip: l10n.generateMedicalReport,
              onPressed: () =>
                  _showGenerateReportDialog(context, l10n, reportApi),
            ),
          ],
        ),
        body: TabBarView(
          children: _tabTypes.map((type) {
            final entries = _historyEntries
                .where((entry) => entry['type'] == type)
                .toList();
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: entries.isEmpty
                  ? Center(
                      child: Text(
                        l10n.noPredictionHistory,
                        style: theme.textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.separated(
                      itemCount: entries.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${l10n.predictionDate}: ${entry['date']}',
                                        style: theme.textTheme.titleMedium,
                                      ),
                                    ),
                                    Chip(
                                      label: Text(entry['risk'] ?? ''),
                                      backgroundColor:
                                          theme.colorScheme.primaryContainer,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  '${l10n.predictionResult}: ${entry['result']}',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${l10n.predictionRisk}: ${entry['risk']}',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showGenerateReportDialog(
      BuildContext context, AppLocalizations l10n, ReportApi reportApi) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return _GenerateReportDialog(l10n: l10n, reportApi: reportApi);
      },
    );
  }
}

class _GenerateReportDialog extends StatefulWidget {
  final AppLocalizations l10n;
  final ReportApi reportApi;

  const _GenerateReportDialog({
    required this.l10n,
    required this.reportApi,
  });

  @override
  State<_GenerateReportDialog> createState() => _GenerateReportDialogState();
}

class _GenerateReportDialogState extends State<_GenerateReportDialog> {
  DateTime? _startDate;
  DateTime? _endDate;
  bool _includePredictions = true;
  bool _isLoading = false;
  String _loadingMessage = '';

  @override
  void initState() {
    super.initState();
    // Initialiser la période par défaut (ex: les 30 derniers jours)
    _endDate = DateTime.now();
    _startDate = _endDate!.subtract(const Duration(days: 30));
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  Future<void> _generateAndShareReport() async {
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.l10n.selectDateRange)),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _loadingMessage = widget.l10n.generatingReport;
    });

    try {
      final String reportId = await widget.reportApi.generateReport(
        periodeDebut: DateFormat('yyyy-MM-dd').format(_startDate!),
        periodeFin: DateFormat('yyyy-MM-dd').format(_endDate!),
        includePredictions: _includePredictions,
      );

      setState(() {
        _loadingMessage = widget.l10n.downloadingReport;
      });

      final String filePath = await widget.reportApi.downloadReport(reportId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.l10n.reportGeneratedSuccessfully)),
        );
        Navigator.of(context).pop(); // Ferme le dialogue

        // Partage du fichier
        // Utilisation de la bonne variable (filePath) et récupération correcte de la traduction locale via le context
      final localizations = AppLocalizations.of(context)!;
        await Share.shareXFiles(
        [XFile(filePath)], 
        text: localizations.shareReport,
        );
// Ou selon la version récente de SharePlus :
// SharePlus.instance.share(...);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.l10n.failedToGenerateReport}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadingMessage = '';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16.0,
        right: 16.0,
        top: 16.0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.l10n.generateMedicalReport,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: Text(widget.l10n.reportPeriod),
            subtitle: Text(
              _startDate != null && _endDate != null
                  ? '${DateFormat('dd/MM/yyyy').format(_startDate!)} - ${DateFormat('dd/MM/yyyy').format(_endDate!)}'
                  : widget.l10n.selectDateRange,
            ),
            trailing: const Icon(Icons.edit),
            onTap: _selectDateRange,
          ),
          SwitchListTile(
            title: Text(widget.l10n.includePredictions),
            value: _includePredictions,
            onChanged: (value) {
              setState(() {
                _includePredictions = value;
              });
            },
            secondary: const Icon(Icons.insights),
          ),
          const SizedBox(height: 24),
          _isLoading
              ? Center(
                  child: Column(
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 8),
                      Text(_loadingMessage),
                    ],
                  ),
                )
              : ElevatedButton.icon(
                  onPressed: _generateAndShareReport,
                  icon: const Icon(Icons.share),
                  label: Text(widget.l10n.generateReport),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
