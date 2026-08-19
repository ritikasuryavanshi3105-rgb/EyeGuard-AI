import 'package:flutter/material.dart';
import '../models/scan_result.dart';
import '../services/ai_service.dart';
import '../services/dummy_data.dart';
import '../widgets/prediction_card.dart';
import 'report_screen.dart';

/// 8. Prediction History Screen with Backend Sync
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<ScanResult> _allScans = [];
  List<ScanResult> _filteredList = [];
  String _selectedFilter = 'All';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _allScans = List.from(DummyDataService.predictionHistory);
    _filteredList = List.from(_allScans);
    _searchController.addListener(_applySearchAndFilter);
    _loadHistoryFromBackend();
  }

  Future<void> _loadHistoryFromBackend() async {
    setState(() => _isLoading = true);
    try {
      final scans = await AIService.fetchHistory();
      if (mounted) {
        setState(() {
          _allScans = scans;
          _isLoading = false;
          _applySearchAndFilter();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _applySearchAndFilter() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      _filteredList = _allScans.where((scan) {
        bool matchesSearch = query.isEmpty ||
            scan.diseaseName.toLowerCase().contains(query) ||
            scan.summary.toLowerCase().contains(query);

        if (_selectedFilter == 'All') return matchesSearch;
        if (_selectedFilter == 'High/Moderate') {
          return matchesSearch &&
              (scan.severity == DiseaseSeverity.moderate ||
                  scan.severity == DiseaseSeverity.severe);
        }
        if (_selectedFilter == 'Normal') {
          return matchesSearch && scan.severity == DiseaseSeverity.normal;
        }

        return matchesSearch;
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prediction History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadHistoryFromBackend,
            tooltip: 'Sync History',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search disease name or findings...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () => _searchController.clear(),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                // Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'High/Moderate', 'Normal'].map((filter) {
                      final isSelected = _selectedFilter == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(filter),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedFilter = filter;
                                _applySearchAndFilter();
                              });
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          if (_isLoading)
            const LinearProgressIndicator(minHeight: 2),

          // History List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadHistoryFromBackend,
              child: _filteredList.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.history_toggle_off_rounded,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No prediction records found',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredList.length,
                      itemBuilder: (context, index) {
                        final scan = _filteredList[index];
                        return PredictionCard(
                          scan: scan,
                          onViewReport: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ReportScreen(scanResult: scan),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
