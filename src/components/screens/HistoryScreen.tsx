import React, { useState } from 'react';
import { Search, Filter, ChevronRight, ArrowLeft } from 'lucide-react';
import { ScreenType, ScanResult } from '../../types';

interface HistoryScreenProps {
  scans: ScanResult[];
  onNavigate: (screen: ScreenType) => void;
  onSelectReport: (scan: ScanResult) => void;
}

export const HistoryScreen: React.FC<HistoryScreenProps> = ({
  scans,
  onNavigate,
  onSelectReport,
}) => {
  const [searchTerm, setSearchTerm] = useState('');
  const [activeFilter, setActiveFilter] = useState<'all' | 'moderate' | 'normal'>('all');

  const filteredScans = scans.filter((scan) => {
    const matchesSearch =
      scan.diseaseName.toLowerCase().includes(searchTerm.toLowerCase()) ||
      scan.summary.toLowerCase().includes(searchTerm.toLowerCase());

    if (activeFilter === 'moderate') return matchesSearch && scan.severity === 'moderate';
    if (activeFilter === 'normal') return matchesSearch && scan.severity === 'normal';
    return matchesSearch;
  });

  return (
    <div className="min-h-full p-5 bg-slate-50 dark:bg-slate-900 text-slate-900 dark:text-white animate-fadeIn space-y-4">
      {/* Header */}
      <div className="flex items-center justify-between">
        <button
          onClick={() => onNavigate('home')}
          className="p-2 -ml-2 text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800 rounded-full transition-colors"
        >
          <ArrowLeft className="w-5 h-5" />
        </button>
        <h3 className="font-bold text-base text-slate-900 dark:text-white">Prediction History</h3>
        <div className="w-8" />
      </div>

      {/* Search & Filter Controls */}
      <div className="space-y-3">
        <div className="relative">
          <Search className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
          <input
            type="text"
            placeholder="Search prediction history..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="w-full pl-10 pr-4 py-2.5 bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-2xl text-xs text-slate-900 dark:text-white focus:outline-none focus:ring-2 focus:ring-emerald-500"
          />
        </div>

        {/* Filter Pills */}
        <div className="flex items-center gap-2 overflow-x-auto pb-1">
          <button
            onClick={() => setActiveFilter('all')}
            className={`px-3 py-1.5 rounded-full text-xs font-semibold transition-all whitespace-nowrap ${
              activeFilter === 'all'
                ? 'bg-emerald-600 text-white shadow-sm'
                : 'bg-white dark:bg-slate-800 text-slate-600 dark:text-slate-300 border border-slate-200 dark:border-slate-700'
            }`}
          >
            All Scans ({scans.length})
          </button>
          <button
            onClick={() => setActiveFilter('moderate')}
            className={`px-3 py-1.5 rounded-full text-xs font-semibold transition-all whitespace-nowrap ${
              activeFilter === 'moderate'
                ? 'bg-emerald-600 text-white shadow-sm'
                : 'bg-white dark:bg-slate-800 text-slate-600 dark:text-slate-300 border border-slate-200 dark:border-slate-700'
            }`}
          >
            Moderate / Severe
          </button>
          <button
            onClick={() => setActiveFilter('normal')}
            className={`px-3 py-1.5 rounded-full text-xs font-semibold transition-all whitespace-nowrap ${
              activeFilter === 'normal'
                ? 'bg-emerald-600 text-white shadow-sm'
                : 'bg-white dark:bg-slate-800 text-slate-600 dark:text-slate-300 border border-slate-200 dark:border-slate-700'
            }`}
          >
            Normal
          </button>
        </div>
      </div>

      {/* Scan History Cards */}
      <div className="space-y-3 pt-1">
        {filteredScans.length === 0 ? (
          <div className="text-center py-12 text-slate-400">
            <p className="text-xs">No prediction history found.</p>
          </div>
        ) : (
          filteredScans.map((scan) => (
            <div
              key={scan.id}
              onClick={() => onSelectReport(scan)}
              className="p-4 bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-2xl shadow-sm hover:shadow-md transition-all cursor-pointer flex items-center gap-4"
            >
              <img
                src={scan.imageUrl}
                alt={scan.diseaseName}
                className="w-16 h-16 rounded-xl object-cover shrink-0"
              />
              <div className="flex-1 min-w-0">
                <div className="flex items-center justify-between gap-2">
                  <h4 className="font-bold text-sm text-slate-900 dark:text-white truncate">
                    {scan.diseaseName}
                  </h4>
                  <span className="px-2 py-0.5 text-[10px] font-bold rounded-full bg-amber-100 dark:bg-amber-950/60 text-amber-700 dark:text-amber-400 border border-amber-200 dark:border-amber-800/50">
                    {scan.severity.toUpperCase()}
                  </span>
                </div>
                <p className="text-xs text-slate-500 dark:text-slate-400 mt-1">
                  Confidence: <span className="font-bold text-emerald-600 dark:text-emerald-400">{scan.confidencePercentage}%</span>
                </p>
                <p className="text-[11px] text-slate-400 mt-0.5">{scan.scanDate}</p>
              </div>
              <ChevronRight className="w-5 h-5 text-slate-400 shrink-0" />
            </div>
          ))
        )}
      </div>
    </div>
  );
};
