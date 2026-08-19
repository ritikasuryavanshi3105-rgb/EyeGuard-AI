import React from 'react';
import { Download, Share2, ArrowLeft, Check, AlertCircle, Utensils, Activity } from 'lucide-react';
import { ScreenType, ScanResult, UserProfile } from '../../types';

interface ReportScreenProps {
  scanResult: ScanResult;
  user: UserProfile;
  onNavigate: (screen: ScreenType) => void;
}

export const ReportScreen: React.FC<ReportScreenProps> = ({
  scanResult,
  user,
  onNavigate,
}) => {
  const handleDownloadPDF = () => {
    alert('AI Medical Report PDF generated and downloaded to your device!');
  };

  return (
    <div className="min-h-full p-5 bg-slate-50 dark:bg-slate-900 text-slate-900 dark:text-white animate-fadeIn space-y-5 pb-20">
      {/* Top Header */}
      <div className="flex items-center justify-between">
        <button
          onClick={() => onNavigate('prediction')}
          className="p-2 -ml-2 text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800 rounded-full transition-colors"
        >
          <ArrowLeft className="w-5 h-5" />
        </button>
        <h3 className="font-bold text-base text-slate-900 dark:text-white">AI Medical Report</h3>
        <button
          onClick={() => alert('Report link copied to clipboard!')}
          className="p-2 text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800 rounded-full transition-colors"
        >
          <Share2 className="w-5 h-5" />
        </button>
      </div>

      {/* Report Header Card */}
      <div className="bg-gradient-to-br from-emerald-600 to-emerald-800 text-white rounded-3xl p-6 shadow-xl space-y-3">
        <div className="flex justify-between items-center text-xs text-emerald-200">
          <span className="font-bold uppercase tracking-wider">EYEGUARD AI CLINICAL REPORT</span>
          <span>ID: #{scanResult.id}</span>
        </div>
        <h2 className="text-2xl font-black">{scanResult.diseaseName}</h2>
        <p className="text-xs text-emerald-100">Scan Date: {scanResult.scanDate}</p>
      </div>

      {/* Patient Info */}
      <div className="bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-2xl p-4 space-y-2">
        <h4 className="text-xs font-bold uppercase text-slate-400">Patient Details</h4>
        <div className="grid grid-cols-2 gap-2 text-xs">
          <div>
            <span className="text-slate-400 block">Name</span>
            <span className="font-semibold text-slate-900 dark:text-white">{user.name}</span>
          </div>
          <div>
            <span className="text-slate-400 block">Email</span>
            <span className="font-semibold text-slate-900 dark:text-white">{user.email}</span>
          </div>
          <div>
            <span className="text-slate-400 block">Confidence</span>
            <span className="font-bold text-emerald-600 dark:text-emerald-400">
              {scanResult.confidencePercentage}%
            </span>
          </div>
          <div>
            <span className="text-slate-400 block">Severity</span>
            <span className="font-semibold text-amber-600 dark:text-amber-400">
              {scanResult.severity.toUpperCase()}
            </span>
          </div>
        </div>
      </div>

      {/* Clinical Findings */}
      <div className="bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-2xl p-5 space-y-3">
        <div className="flex items-center gap-2 text-emerald-600 dark:text-emerald-400 font-bold text-sm">
          <Activity className="w-4 h-4" />
          <span>Clinical Findings</span>
        </div>
        <ul className="space-y-2">
          {scanResult.findings.map((f, i) => (
            <li key={i} className="flex items-start gap-2 text-xs text-slate-700 dark:text-slate-300">
              <span className="w-1.5 h-1.5 rounded-full bg-emerald-500 mt-1.5 shrink-0" />
              <span>{f}</span>
            </li>
          ))}
        </ul>
      </div>

      {/* Recommendations */}
      <div className="bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-2xl p-5 space-y-3">
        <div className="flex items-center gap-2 text-indigo-600 dark:text-indigo-400 font-bold text-sm">
          <AlertCircle className="w-4 h-4" />
          <span>Specialist Recommendations</span>
        </div>
        <ul className="space-y-2">
          {scanResult.recommendations.map((r, i) => (
            <li key={i} className="flex items-start gap-2 text-xs text-slate-700 dark:text-slate-300">
              <span className="w-1.5 h-1.5 rounded-full bg-indigo-500 mt-1.5 shrink-0" />
              <span>{r}</span>
            </li>
          ))}
        </ul>
      </div>

      {/* Dietary Guidance */}
      <div className="bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-2xl p-5 space-y-4">
        <div className="flex items-center gap-2 text-amber-600 dark:text-amber-400 font-bold text-sm">
          <Utensils className="w-4 h-4" />
          <span>Dietary & Nutritional Guidance</span>
        </div>

        <div className="space-y-2">
          <h5 className="text-xs font-bold text-emerald-600 dark:text-emerald-400">Foods to Consume:</h5>
          <ul className="space-y-1.5">
            {scanResult.foodsToEat.map((food, i) => (
              <li key={i} className="flex items-start gap-2 text-xs text-slate-700 dark:text-slate-300">
                <Check className="w-3.5 h-3.5 text-emerald-500 shrink-0 mt-0.5" />
                <span>{food}</span>
              </li>
            ))}
          </ul>
        </div>

        <div className="space-y-2 pt-2 border-t border-slate-100 dark:border-slate-700">
          <h5 className="text-xs font-bold text-rose-600 dark:text-rose-400">Foods to Limit / Avoid:</h5>
          <ul className="space-y-1.5">
            {scanResult.foodsToAvoid.map((food, i) => (
              <li key={i} className="flex items-start gap-2 text-xs text-slate-700 dark:text-slate-300">
                <span className="w-1.5 h-1.5 rounded-full bg-rose-500 mt-1.5 shrink-0" />
                <span>{food}</span>
              </li>
            ))}
          </ul>
        </div>
      </div>

      {/* Download PDF Button */}
      <button
        onClick={handleDownloadPDF}
        className="w-full py-3.5 px-4 bg-emerald-600 hover:bg-emerald-500 text-white font-bold text-sm rounded-2xl shadow-lg shadow-emerald-600/25 transition-all flex items-center justify-center gap-2 active:scale-98"
      >
        <Download className="w-4 h-4" />
        <span>Download PDF Report</span>
      </button>
    </div>
  );
};
