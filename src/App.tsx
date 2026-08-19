import React, { useState } from 'react';
import { ScreenType, ScanResult, UserProfile } from './types';
import { initialUser, sampleScans } from './data/mockData';
import { Header } from './components/Header';
import { FlutterCodeViewer } from './components/FlutterCodeViewer';
import { SplashScreen } from './components/screens/SplashScreen';
import { LoginScreen } from './components/screens/LoginScreen';
import { SignupScreen } from './components/screens/SignupScreen';
import { HomeScreen } from './components/screens/HomeScreen';
import { ScanScreen } from './components/screens/ScanScreen';
import { AnalysisScreen } from './components/screens/AnalysisScreen';
import { PredictionScreen } from './components/screens/PredictionScreen';
import { ReportScreen } from './components/screens/ReportScreen';
import { HistoryScreen } from './components/screens/HistoryScreen';
import { ChatScreen } from './components/screens/ChatScreen';
import { ProfileScreen } from './components/screens/ProfileScreen';

export default function App() {
  const [currentScreen, setCurrentScreen] = useState<ScreenType>('home');
  const [user, setUser] = useState<UserProfile>(initialUser);
  const [scans, setScans] = useState<ScanResult[]>(sampleScans);
  const [selectedScan, setSelectedScan] = useState<ScanResult>(sampleScans[0]);
  const [scanImage, setScanImage] = useState<string>(sampleScans[0].imageUrl);
  const [showCodeInspector, setShowCodeInspector] = useState(false);
  const [isMobileFrame, setIsMobileFrame] = useState(true);
  const [isDarkMode, setIsDarkMode] = useState(false);

  const handleStartAnalysis = (image: string) => {
    setScanImage(image);
    setCurrentScreen('analysis');
  };

  const handleAnalysisFinished = (result: ScanResult) => {
    const newScan: ScanResult = {
      ...result,
      id: `scan_${Date.now()}`,
      imageUrl: scanImage,
      scanDate: 'Just now',
    };
    setSelectedScan(newScan);
    setScans((prev) => [newScan, ...prev]);
    setCurrentScreen('prediction');
  };

  const handleSelectReport = (scan: ScanResult) => {
    setSelectedScan(scan);
    setCurrentScreen('report');
  };

  const renderScreen = () => {
    switch (currentScreen) {
      case 'splash':
        return <SplashScreen onNavigate={setCurrentScreen} />;
      case 'login':
        return <LoginScreen onNavigate={setCurrentScreen} />;
      case 'signup':
        return <SignupScreen onNavigate={setCurrentScreen} />;
      case 'home':
        return (
          <HomeScreen
            user={user}
            recentScan={scans[0]}
            onNavigate={setCurrentScreen}
            onSelectReport={handleSelectReport}
          />
        );
      case 'scan':
        return (
          <ScanScreen
            onNavigate={setCurrentScreen}
            onStartAnalysis={handleStartAnalysis}
          />
        );
      case 'analysis':
        return (
          <AnalysisScreen
            image={scanImage}
            onFinished={handleAnalysisFinished}
          />
        );
      case 'prediction':
        return (
          <PredictionScreen
            scanResult={selectedScan}
            onNavigate={setCurrentScreen}
          />
        );
      case 'report':
        return (
          <ReportScreen
            scanResult={selectedScan}
            user={user}
            onNavigate={setCurrentScreen}
          />
        );
      case 'history':
        return (
          <HistoryScreen
            scans={scans}
            onNavigate={setCurrentScreen}
            onSelectReport={handleSelectReport}
          />
        );
      case 'chat':
        return <ChatScreen onNavigate={setCurrentScreen} />;
      case 'profile':
        return (
          <ProfileScreen
            user={user}
            onNavigate={setCurrentScreen}
            isDarkMode={isDarkMode}
            onToggleDarkMode={() => setIsDarkMode(!isDarkMode)}
          />
        );
      default:
        return (
          <HomeScreen
            user={user}
            recentScan={scans[0]}
            onNavigate={setCurrentScreen}
            onSelectReport={handleSelectReport}
          />
        );
    }
  };

  return (
    <div className={`min-h-screen flex flex-col ${isDarkMode ? 'dark bg-slate-950' : 'bg-slate-100'}`}>
      {/* Navigation & Controls Bar */}
      <Header
        currentScreen={currentScreen}
        onNavigate={setCurrentScreen}
        showCodeInspector={showCodeInspector}
        onToggleCodeInspector={() => setShowCodeInspector(!showCodeInspector)}
        isMobileFrame={isMobileFrame}
        onToggleMobileFrame={() => setIsMobileFrame(!isMobileFrame)}
        isDarkMode={isDarkMode}
        onToggleDarkMode={() => setIsDarkMode(!isDarkMode)}
      />

      {/* Main Preview Container */}
      <main className="flex-1 flex items-center justify-center p-2 sm:p-6 overflow-hidden">
        {isMobileFrame ? (
          /* Mobile Phone Frame Wrapper */
          <div className="w-full max-w-[410px] h-[840px] max-h-[90vh] bg-slate-900 dark:bg-slate-950 rounded-[48px] p-3 shadow-2xl ring-1 ring-slate-800 flex flex-col relative overflow-hidden border-4 border-slate-800">
            {/* Phone Notch */}
            <div className="w-32 h-5 bg-slate-900 rounded-b-2xl mx-auto absolute top-0 left-1/2 -translate-x-1/2 z-30 flex items-center justify-center gap-2">
              <div className="w-3 h-3 rounded-full bg-slate-800" />
              <div className="w-8 h-1.5 rounded-full bg-slate-800" />
            </div>

            {/* Screen Content Wrapper */}
            <div className="w-full h-full bg-white dark:bg-slate-900 rounded-[38px] overflow-y-auto overflow-x-hidden relative shadow-inner">
              {renderScreen()}
            </div>
          </div>
        ) : (
          /* Desktop / Expanded View Wrapper */
          <div className="w-full max-w-4xl h-[85vh] bg-white dark:bg-slate-900 rounded-3xl shadow-2xl border border-slate-200 dark:border-slate-800 overflow-y-auto overflow-x-hidden">
            {renderScreen()}
          </div>
        )}
      </main>

      {/* Code Inspector Modal */}
      {showCodeInspector && (
        <FlutterCodeViewer onClose={() => setShowCodeInspector(false)} />
      )}
    </div>
  );
}
