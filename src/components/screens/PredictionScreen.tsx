import React from 'react';
import { FileText, RotateCcw, Home, ShieldAlert, CheckCircle2 } from 'lucide-react';
import { ScreenType, ScanResult } from '../../types';

interface PredictionScreenProps {
  scanResult: ScanResult;
  onNavigate: (screen: ScreenType) => void;
}

export const PredictionScreen: React.FC<PredictionScreenProps> = ({
  scanResult,
  onNavigate,
}) => {
  return (
    <div className="min-h-full p-5 bg-slate-50 dark:bg-slate-900 text-slate-900 dark:text-white animate-fadeIn space-y-5">
      {/* Header */}
      <div className="text-center space-y-1">
        <h3 className="font-bold text-lg text-slate-900 dark:text-white">AI Prediction Result</h3>
        <p className="text-xs text-slate-500 dark:text-slate-400">Analysis completed successfully</p>
      </div>

      {/* Retina Image */}
      <div className="rounded-2xl overflow-hidden border border-slate-200 dark:border-slate-700 h-48 shadow-sm">
        <img src={scanResult.imageUrl} alt={scanResult.diseaseName} className="w-full h-full object-cover" />
      </div>

      {/* Results Card */}
      <div className="bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-3xl p-5 space-y-4 shadow-sm">
        <div className="flex items-center justify-between">
          <span className="text-xs font-semibold text-slate-400 uppercase tracking-wider">Condition</span>
          <span className="px-2.5 py-1 text-xs font-bold rounded-full bg-amber-100 dark:bg-amber-950/60 text-amber-700 dark:text-amber-400 border border-amber-200 dark:border-amber-800/50">
            Severity: {scanResult.severity.toUpperCase()}
          </span>
        </div>

        <h2 className="text-2xl font-black text-slate-900 dark:text-white">{scanResult.diseaseName}</h2>

        {/* Confidence Meter Bar */}
        <div className="space-y-2 pt-1">
          <div className="flex justify-between text-xs">
            <span className="font-semibold text-slate-600 dark:text-slate-300">AI Confidence Score</span>
            <span className="font-bold text-emerald-600 dark:text-emerald-400">
              {scanResult.confidencePercentage}%
            </span>
          </div>
          <div className="w-full bg-slate-100 dark:bg-slate-700 h-3 rounded-full overflow-hidden">
            <div
              className="bg-emerald-500 h-full rounded-full transition-all"
              style={{ width: `${scanResult.confidencePercentage}%` }}
            />
          </div>
        </div>

        {/* AI Summary */}
        <div className="pt-2 border-t border-slate-100 dark:border-slate-700 space-y-1">
          <h4 className="text-xs font-bold text-slate-900 dark:text-white">Clinical Summary</h4>
          <p className="text-xs text-slate-600 dark:text-slate-300 leading-relaxed">
            {scanResult.summary}
          </p>
        </div>
      </div>

      {/* Action Buttons */}
      <div className="space-y-2.5 pt-2">
        <button
          onClick={() => onNavigate('report')}
          className="w-full py-3.5 px-4 bg-emerald-600 hover:bg-emerald-500 text-white font-bold text-sm rounded-2xl shadow-lg shadow-emerald-600/25 transition-all flex items-center justify-center gap-2 active:scale-98"
        >
          <FileText className="w-4 h-4" />
          <span>View AI Medical Report</span>
        </button>

        <button
          onClick={() => onNavigate('scan')}
          className="w-full py-3 px-4 bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 text-slate-800 dark:text-slate-200 font-semibold text-sm rounded-2xl hover:bg-slate-50 transition-all flex items-center justify-center gap-2"
        >
          <RotateCcw className="w-4 h-4 text-emerald-600" />
          <span>Scan Another Retina</span>
        </button>

        <button
          onClick={() => onNavigate('home')}
          className="w-full py-2.5 text-xs text-slate-500 dark:text-slate-400 hover:underline text-center font-medium"
        >
          Back to Dashboard
        </button>
      </div>
    </div>
  );
};
