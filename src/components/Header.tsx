import React from 'react';
import { Eye, Code2, Smartphone, Monitor, Moon, Sun, Sparkles } from 'lucide-react';
import { ScreenType } from '../types';

interface HeaderProps {
  currentScreen: ScreenType;
  onNavigate: (screen: ScreenType) => void;
  showCodeInspector: boolean;
  onToggleCodeInspector: () => void;
  isMobileFrame: boolean;
  onToggleMobileFrame: () => void;
  isDarkMode: boolean;
  onToggleDarkMode: () => void;
}

export const Header: React.FC<HeaderProps> = ({
  currentScreen,
  onNavigate,
  showCodeInspector,
  onToggleCodeInspector,
  isMobileFrame,
  onToggleMobileFrame,
  isDarkMode,
  onToggleDarkMode,
}) => {
  const screens: { id: ScreenType; label: string }[] = [
    { id: 'splash', label: '1. Splash' },
    { id: 'login', label: '2. Login' },
    { id: 'home', label: '3. Dashboard' },
    { id: 'scan', label: '4. Scan Retina' },
    { id: 'analysis', label: '5. AI Analysis' },
    { id: 'prediction', label: '6. Prediction' },
    { id: 'report', label: '7. Medical Report' },
    { id: 'history', label: '8. History' },
    { id: 'chat', label: '9. AI Chat' },
    { id: 'profile', label: '10. Profile' },
  ];

  return (
    <header className="bg-emerald-950 text-emerald-50 border-b border-emerald-800/50 px-4 py-2.5 flex items-center justify-between gap-4 sticky top-0 z-50 shadow-md">
      {/* Brand */}
      <div className="flex items-center gap-3 shrink-0">
        <div className="w-9 h-9 rounded-xl bg-emerald-600 flex items-center justify-center text-white shadow-lg shadow-emerald-600/30">
          <Eye className="w-5 h-5" />
        </div>
        <div>
          <div className="flex items-center gap-2">
            <h1 className="font-bold text-base tracking-tight text-white">EyeGuard AI</h1>
            <span className="px-2 py-0.5 text-[10px] font-semibold bg-emerald-500/20 text-emerald-300 rounded-full border border-emerald-500/30">
              Flutter v3.0
            </span>
          </div>
          <p className="text-xs text-emerald-300/70 hidden sm:block">AI Eye Disease Screening & Analysis</p>
        </div>
      </div>

      {/* Screen Navigator Quick Jump */}
      <div className="hidden md:flex items-center gap-1 bg-emerald-900/60 p-1 rounded-xl border border-emerald-800/60 overflow-x-auto max-w-xl">
        {screens.map((screen) => (
          <button
            key={screen.id}
            onClick={() => onNavigate(screen.id)}
            className={`px-2.5 py-1 text-xs font-medium rounded-lg transition-all whitespace-nowrap ${
              currentScreen === screen.id
                ? 'bg-emerald-500 text-white shadow-sm font-semibold'
                : 'text-emerald-200/80 hover:text-white hover:bg-emerald-800/40'
            }`}
          >
            {screen.label}
          </button>
        ))}
      </div>

      {/* Control Actions */}
      <div className="flex items-center gap-2 shrink-0">
        <button
          onClick={onToggleMobileFrame}
          title={isMobileFrame ? 'Switch to Full Screen View' : 'Switch to Mobile Frame'}
          className="p-2 rounded-lg bg-emerald-900/80 hover:bg-emerald-800 text-emerald-200 hover:text-white border border-emerald-700/50 transition-colors text-xs flex items-center gap-1.5"
        >
          {isMobileFrame ? <Monitor className="w-4 h-4" /> : <Smartphone className="w-4 h-4" />}
          <span className="hidden lg:inline">{isMobileFrame ? 'Desktop' : 'Mobile'}</span>
        </button>

        <button
          onClick={onToggleCodeInspector}
          className={`p-2 rounded-lg border transition-all text-xs font-medium flex items-center gap-1.5 ${
            showCodeInspector
              ? 'bg-emerald-500 text-white border-emerald-400 shadow-md shadow-emerald-500/20'
              : 'bg-emerald-900/80 hover:bg-emerald-800 text-emerald-200 hover:text-white border-emerald-700/50'
          }`}
          title="Inspect Flutter Dart Source Code"
        >
          <Code2 className="w-4 h-4" />
          <span className="hidden sm:inline">Dart Code</span>
        </button>

        <button
          onClick={onToggleDarkMode}
          className="p-2 rounded-lg bg-emerald-900/80 hover:bg-emerald-800 text-emerald-200 hover:text-white border border-emerald-700/50 transition-colors"
          title="Toggle Theme Mode"
        >
          {isDarkMode ? <Sun className="w-4 h-4 text-amber-300" /> : <Moon className="w-4 h-4" />}
        </button>
      </div>
    </header>
  );
};
