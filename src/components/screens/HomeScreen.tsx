import React from 'react';
import { Eye, History, Bot, User, Bell, ChevronRight, Lightbulb, CheckCircle2, ShieldAlert } from 'lucide-react';
import { ScreenType, UserProfile, ScanResult } from '../../types';

interface HomeScreenProps {
  user: UserProfile;
  recentScan: ScanResult;
  onNavigate: (screen: ScreenType) => void;
  onSelectReport: (scan: ScanResult) => void;
}

export const HomeScreen: React.FC<HomeScreenProps> = ({
  user,
  recentScan,
  onNavigate,
  onSelectReport,
}) => {
  return (
    <div className="min-h-full pb-20 bg-slate-50 dark:bg-slate-900 text-slate-900 dark:text-white animate-fadeIn">
      {/* Top Header */}
      <div className="bg-white dark:bg-slate-800 px-5 py-4 border-b border-slate-100 dark:border-slate-700/60 flex items-center justify-between sticky top-0 z-10 shadow-sm">
        <div className="flex items-center gap-3">
          <img
            src={user.avatarUrl}
            alt={user.name}
            className="w-10 h-10 rounded-full object-cover ring-2 ring-emerald-500/30"
          />
          <div>
            <h2 className="font-bold text-sm text-slate-900 dark:text-white">Hello, {user.name} 👋</h2>
            <p className="text-xs text-slate-500 dark:text-slate-400">Welcome to EyeGuard AI</p>
          </div>
        </div>
        <button
          onClick={() => alert('No new notifications')}
          className="p-2.5 rounded-full hover:bg-slate-100 dark:hover:bg-slate-700 text-slate-600 dark:text-slate-300 transition-colors"
        >
          <Bell className="w-5 h-5" />
        </button>
      </div>

      <div className="p-5 space-y-5">
        {/* AI Health Score Hero Banner */}
        <div className="bg-gradient-to-br from-emerald-600 to-emerald-800 text-white rounded-3xl p-6 shadow-xl shadow-emerald-600/20 relative overflow-hidden flex items-center justify-between">
          <div className="space-y-3 z-10">
            <div>
              <h3 className="text-xl font-bold">AI Health Score</h3>
              <p className="text-xs text-emerald-100/90 mt-0.5">Based on recent retinal scans</p>
            </div>
            <div className="inline-flex items-center gap-1.5 bg-emerald-500/30 backdrop-blur-md px-3 py-1 rounded-full text-xs font-semibold text-emerald-100 border border-emerald-400/30">
              <CheckCircle2 className="w-3.5 h-3.5 text-emerald-200" />
              <span>Status: Optimal</span>
            </div>
          </div>

          {/* Circular Score Badge */}
          <div className="relative w-24 h-28 flex items-center justify-center shrink-0">
            <svg className="w-24 h-24 transform -rotate-90">
              <circle cx="48" cy="48" r="40" stroke="rgba(255,255,255,0.2)" strokeWidth="8" fill="transparent" />
              <circle
                cx="48"
                cy="48"
                r="40"
                stroke="#ffffff"
                strokeWidth="8"
                strokeDasharray={2 * Math.PI * 40}
                strokeDashoffset={2 * Math.PI * 40 * (1 - user.healthScore / 100)}
                strokeLinecap="round"
                fill="transparent"
              />
            </svg>
            <div className="absolute inset-0 flex flex-col items-center justify-center text-center">
              <span className="text-2xl font-black text-white">{user.healthScore}</span>
              <span className="text-[10px] text-emerald-100 font-medium">/100</span>
            </div>
          </div>
        </div>

        {/* Quick Actions Bento Grid */}
        <div className="space-y-2">
          <h4 className="text-sm font-bold text-slate-900 dark:text-white px-1">Quick Actions</h4>
          <div className="grid grid-cols-2 gap-3">
            <button
              onClick={() => onNavigate('scan')}
              className="p-4 bg-emerald-600 hover:bg-emerald-500 text-white rounded-2xl shadow-lg shadow-emerald-600/20 text-left transition-all active:scale-98 flex flex-col justify-between h-28"
            >
              <div className="p-2.5 bg-white/20 backdrop-blur-md w-fit rounded-xl">
                <Eye className="w-6 h-6 text-white" />
              </div>
              <span className="font-bold text-sm">Scan Retina</span>
            </button>

            <button
              onClick={() => onNavigate('history')}
              className="p-4 bg-white dark:bg-slate-800 hover:bg-slate-100 dark:hover:bg-slate-700/80 border border-slate-200 dark:border-slate-700 text-slate-900 dark:text-white rounded-2xl shadow-sm text-left transition-all active:scale-98 flex flex-col justify-between h-28"
            >
              <div className="p-2.5 bg-indigo-50 dark:bg-indigo-950/60 text-indigo-600 dark:text-indigo-400 w-fit rounded-xl">
                <History className="w-6 h-6" />
              </div>
              <span className="font-bold text-sm">History</span>
            </button>

            <button
              onClick={() => onNavigate('chat')}
              className="p-4 bg-white dark:bg-slate-800 hover:bg-slate-100 dark:hover:bg-slate-700/80 border border-slate-200 dark:border-slate-700 text-slate-900 dark:text-white rounded-2xl shadow-sm text-left transition-all active:scale-98 flex flex-col justify-between h-28"
            >
              <div className="p-2.5 bg-teal-50 dark:bg-teal-950/60 text-teal-600 dark:text-teal-400 w-fit rounded-xl">
                <Bot className="w-6 h-6" />
              </div>
              <span className="font-bold text-sm">AI Assistant</span>
            </button>

            <button
              onClick={() => onNavigate('profile')}
              className="p-4 bg-white dark:bg-slate-800 hover:bg-slate-100 dark:hover:bg-slate-700/80 border border-slate-200 dark:border-slate-700 text-slate-900 dark:text-white rounded-2xl shadow-sm text-left transition-all active:scale-98 flex flex-col justify-between h-28"
            >
              <div className="p-2.5 bg-slate-100 dark:bg-slate-700 text-slate-600 dark:text-slate-300 w-fit rounded-xl">
                <User className="w-6 h-6" />
              </div>
              <span className="font-bold text-sm">Profile</span>
            </button>
          </div>
        </div>

        {/* Recent Scan Widget */}
        <div className="space-y-2">
          <div className="flex items-center justify-between px-1">
            <h4 className="text-sm font-bold text-slate-900 dark:text-white">Recent Scan</h4>
            <button
              onClick={() => onNavigate('history')}
              className="text-xs font-semibold text-emerald-600 dark:text-emerald-400 hover:underline"
            >
              View All
            </button>
          </div>

          <div
            onClick={() => onSelectReport(recentScan)}
            className="p-4 bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-2xl shadow-sm hover:shadow-md transition-all cursor-pointer flex items-center gap-4"
          >
            <img
              src={recentScan.imageUrl}
              alt={recentScan.diseaseName}
              className="w-16 h-16 rounded-xl object-cover shrink-0"
            />
            <div className="flex-1 min-w-0">
              <div className="flex items-center justify-between gap-2">
                <h5 className="font-bold text-sm text-slate-900 dark:text-white truncate">
                  {recentScan.diseaseName}
                </h5>
                <span className="px-2 py-0.5 text-[10px] font-bold rounded-full bg-amber-100 dark:bg-amber-950/60 text-amber-700 dark:text-amber-400 border border-amber-200 dark:border-amber-800/50">
                  {recentScan.severity.toUpperCase()}
                </span>
              </div>
              <p className="text-xs text-slate-500 dark:text-slate-400 mt-1">
                Confidence: <span className="font-bold text-emerald-600 dark:text-emerald-400">{recentScan.confidencePercentage}%</span>
              </p>
              <p className="text-[11px] text-slate-400 mt-0.5">{recentScan.scanDate}</p>
            </div>
            <ChevronRight className="w-5 h-5 text-slate-400 shrink-0" />
          </div>
        </div>

        {/* Daily Eye Tip Card */}
        <div className="p-4 bg-emerald-50 dark:bg-emerald-950/40 border border-emerald-100 dark:border-emerald-800/40 rounded-2xl flex items-start gap-3">
          <div className="p-2 bg-emerald-600 text-white rounded-xl shrink-0">
            <Lightbulb className="w-5 h-5" />
          </div>
          <div className="space-y-1">
            <h5 className="font-bold text-xs text-emerald-900 dark:text-emerald-300">Daily Eye Care Tip</h5>
            <p className="text-xs text-emerald-800/80 dark:text-emerald-300/80 leading-relaxed">
              Follow the 20-20-20 rule: Every 20 minutes of screen time, look at an object 20 feet away for at least 20 seconds.
            </p>
          </div>
        </div>
      </div>

      {/* Bottom Navigation Bar */}
      <div className="fixed bottom-0 left-0 right-0 max-w-md mx-auto bg-white/90 dark:bg-slate-900/90 backdrop-blur-lg border-t border-slate-200 dark:border-slate-800 px-6 py-2.5 flex items-center justify-around z-40">
        <button
          onClick={() => onNavigate('home')}
          className="flex flex-col items-center gap-1 text-emerald-600 dark:text-emerald-400 font-bold"
        >
          <Eye className="w-5 h-5" />
          <span className="text-[10px]">Home</span>
        </button>
        <button
          onClick={() => onNavigate('scan')}
          className="flex flex-col items-center gap-1 text-slate-400 hover:text-slate-600 dark:hover:text-slate-200"
        >
          <Eye className="w-5 h-5" />
          <span className="text-[10px]">Scan</span>
        </button>
        <button
          onClick={() => onNavigate('history')}
          className="flex flex-col items-center gap-1 text-slate-400 hover:text-slate-600 dark:hover:text-slate-200"
        >
          <History className="w-5 h-5" />
          <span className="text-[10px]">History</span>
        </button>
        <button
          onClick={() => onNavigate('profile')}
          className="flex flex-col items-center gap-1 text-slate-400 hover:text-slate-600 dark:hover:text-slate-200"
        >
          <User className="w-5 h-5" />
          <span className="text-[10px]">Profile</span>
        </button>
      </div>
    </div>
  );
};
