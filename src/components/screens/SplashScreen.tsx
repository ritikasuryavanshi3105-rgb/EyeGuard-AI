import React, { useEffect } from 'react';
import { Eye, Loader2 } from 'lucide-react';
import { ScreenType } from '../../types';

interface SplashScreenProps {
  onNavigate: (screen: ScreenType) => void;
}

export const SplashScreen: React.FC<SplashScreenProps> = ({ onNavigate }) => {
  useEffect(() => {
    const timer = setTimeout(() => {
      onNavigate('login');
    }, 2200);
    return () => clearTimeout(timer);
  }, [onNavigate]);

  return (
    <div className="min-h-full flex flex-col items-center justify-between p-8 bg-white dark:bg-slate-900 text-slate-900 dark:text-white animate-fadeIn">
      <div className="my-auto text-center flex flex-col items-center">
        {/* Animated Eye Logo */}
        <div className="relative mb-6">
          <div className="w-28 h-28 rounded-full bg-emerald-50 dark:bg-emerald-950/60 flex items-center justify-center text-emerald-600 dark:text-emerald-400 shadow-xl shadow-emerald-600/10 border border-emerald-100 dark:border-emerald-800/40 animate-pulse">
            <Eye className="w-14 h-14" />
          </div>
        </div>

        <h1 className="text-3xl font-bold text-emerald-700 dark:text-emerald-400 tracking-tight mb-2">
          EyeGuard AI
        </h1>
        <p className="text-sm text-slate-500 dark:text-slate-400 max-w-xs font-medium">
          AI-Powered Eye Disease Detection System
        </p>
      </div>

      <div className="flex flex-col items-center gap-3 mb-6">
        <Loader2 className="w-6 h-6 text-emerald-600 dark:text-emerald-400 animate-spin" />
        <span className="text-xs font-semibold text-emerald-700 dark:text-emerald-400 uppercase tracking-widest">
          Version 1.0.0
        </span>
      </div>
    </div>
  );
};
