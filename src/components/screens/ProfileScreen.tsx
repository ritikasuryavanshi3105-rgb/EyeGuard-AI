import React, { useState } from 'react';
import { User, Bell, Moon, Shield, HelpCircle, LogOut, ChevronRight, ArrowLeft } from 'lucide-react';
import { ScreenType, UserProfile } from '../../types';

interface ProfileScreenProps {
  user: UserProfile;
  onNavigate: (screen: ScreenType) => void;
  isDarkMode: boolean;
  onToggleDarkMode: () => void;
}

export const ProfileScreen: React.FC<ProfileScreenProps> = ({
  user,
  onNavigate,
  isDarkMode,
  onToggleDarkMode,
}) => {
  const [notifications, setNotifications] = useState(user.notificationsEnabled);

  return (
    <div className="min-h-full p-5 bg-slate-50 dark:bg-slate-900 text-slate-900 dark:text-white animate-fadeIn space-y-5 pb-20">
      {/* Header */}
      <div className="flex items-center justify-between">
        <button
          onClick={() => onNavigate('home')}
          className="p-2 -ml-2 text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800 rounded-full transition-colors"
        >
          <ArrowLeft className="w-5 h-5" />
        </button>
        <h3 className="font-bold text-base text-slate-900 dark:text-white">Profile & Settings</h3>
        <div className="w-8" />
      </div>

      {/* User Info Header */}
      <div className="bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-3xl p-6 text-center space-y-3 shadow-sm">
        <div className="relative inline-block">
          <img
            src={user.avatarUrl}
            alt={user.name}
            className="w-24 h-24 rounded-full object-cover ring-4 ring-emerald-500/20 mx-auto"
          />
        </div>
        <div>
          <h2 className="text-xl font-bold text-slate-900 dark:text-white">{user.name}</h2>
          <p className="text-xs text-slate-500 dark:text-slate-400">{user.email}</p>
          <p className="text-[11px] text-slate-400 mt-0.5">{user.phone}</p>
        </div>
      </div>

      {/* Quick Metrics */}
      <div className="grid grid-cols-2 gap-3">
        <div className="p-4 bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-2xl text-center space-y-1 shadow-sm">
          <span className="text-xs text-slate-400 font-medium">Total Scans</span>
          <p className="text-2xl font-black text-emerald-600 dark:text-emerald-400">{user.totalScans}</p>
        </div>
        <div className="p-4 bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-2xl text-center space-y-1 shadow-sm">
          <span className="text-xs text-slate-400 font-medium">Health Score</span>
          <p className="text-2xl font-black text-emerald-600 dark:text-emerald-400">{user.healthScore}/100</p>
        </div>
      </div>

      {/* Settings Options List */}
      <div className="bg-white dark:bg-slate-800 border border-slate-200 dark:border-slate-700 rounded-3xl overflow-hidden divide-y divide-slate-100 dark:divide-slate-700/60 shadow-sm">
        <button
          onClick={() => alert('Profile editing activated')}
          className="w-full p-4 flex items-center justify-between hover:bg-slate-50 dark:hover:bg-slate-700/50 transition-colors text-left"
        >
          <div className="flex items-center gap-3">
            <User className="w-5 h-5 text-emerald-600 dark:text-emerald-400" />
            <span className="text-xs font-semibold text-slate-900 dark:text-white">Edit Profile</span>
          </div>
          <ChevronRight className="w-4 h-4 text-slate-400" />
        </button>

        <div className="p-4 flex items-center justify-between">
          <div className="flex items-center gap-3">
            <Moon className="w-5 h-5 text-emerald-600 dark:text-emerald-400" />
            <span className="text-xs font-semibold text-slate-900 dark:text-white">Dark Mode</span>
          </div>
          <button
            onClick={onToggleDarkMode}
            className={`w-11 h-6 rounded-full transition-colors p-0.5 ${
              isDarkMode ? 'bg-emerald-600' : 'bg-slate-300'
            }`}
          >
            <div
              className={`w-5 h-5 rounded-full bg-white transition-transform ${
                isDarkMode ? 'translate-x-5' : 'translate-x-0'
              }`}
            />
          </button>
        </div>

        <div className="p-4 flex items-center justify-between">
          <div className="flex items-center gap-3">
            <Bell className="w-5 h-5 text-emerald-600 dark:text-emerald-400" />
            <span className="text-xs font-semibold text-slate-900 dark:text-white">Notifications</span>
          </div>
          <button
            onClick={() => setNotifications(!notifications)}
            className={`w-11 h-6 rounded-full transition-colors p-0.5 ${
              notifications ? 'bg-emerald-600' : 'bg-slate-300'
            }`}
          >
            <div
              className={`w-5 h-5 rounded-full bg-white transition-transform ${
                notifications ? 'translate-x-5' : 'translate-x-0'
              }`}
            />
          </button>
        </div>

        <button
          onClick={() => alert('Privacy policy statement opened')}
          className="w-full p-4 flex items-center justify-between hover:bg-slate-50 dark:hover:bg-slate-700/50 transition-colors text-left"
        >
          <div className="flex items-center gap-3">
            <Shield className="w-5 h-5 text-emerald-600 dark:text-emerald-400" />
            <span className="text-xs font-semibold text-slate-900 dark:text-white">Privacy Policy</span>
          </div>
          <ChevronRight className="w-4 h-4 text-slate-400" />
        </button>

        <button
          onClick={() => alert('Support team contacted')}
          className="w-full p-4 flex items-center justify-between hover:bg-slate-50 dark:hover:bg-slate-700/50 transition-colors text-left"
        >
          <div className="flex items-center gap-3">
            <HelpCircle className="w-5 h-5 text-emerald-600 dark:text-emerald-400" />
            <span className="text-xs font-semibold text-slate-900 dark:text-white">Help & Support</span>
          </div>
          <ChevronRight className="w-4 h-4 text-slate-400" />
        </button>
      </div>

      {/* Logout Button */}
      <button
        onClick={() => onNavigate('login')}
        className="w-full py-3 px-4 border border-rose-200 dark:border-rose-900/60 hover:bg-rose-50 dark:hover:bg-rose-950/30 text-rose-600 dark:text-rose-400 font-semibold text-xs rounded-2xl transition-all flex items-center justify-center gap-2"
      >
        <LogOut className="w-4 h-4" />
        <span>Logout</span>
      </button>
    </div>
  );
};
