import React, { useState } from 'react';
import { Camera, Image as ImageIcon, Sparkles, CheckCircle2, AlertTriangle, ArrowLeft } from 'lucide-react';
import { ScreenType } from '../../types';

interface ScanScreenProps {
  onNavigate: (screen: ScreenType) => void;
  onStartAnalysis: (image: string) => void;
}

export const ScanScreen: React.FC<ScanScreenProps> = ({ onNavigate, onStartAnalysis }) => {
  const [selectedImage, setSelectedImage] = useState<string | null>(null);
  const [isChecking, setIsChecking] = useState(false);
  const [qualityPassed, setQualityPassed] = useState(false);

  const sampleRetinaImages = [
    'https://images.unsplash.com/photo-1579684385127-1ef15d508118?w=800&q=80',
    'https://images.unsplash.com/photo-1584515979956-d9f6e5d09982?w=800&q=80',
    'https://images.unsplash.com/photo-1530497610245-94d3c16cda28?w=800&q=80',
  ];

  const handleSelectImage = (img: string) => {
    setSelectedImage(img);
    setIsChecking(true);
    setQualityPassed(false);
    setTimeout(() => {
      setIsChecking(false);
      setQualityPassed(true);
    }, 1000);
  };

  return (
    <div className="min-h-full p-5 bg-white dark:bg-slate-900 text-slate-900 dark:text-white animate-fadeIn flex flex-col justify-between">
      <div className="space-y-5">
        {/* Top Header */}
        <div className="flex items-center justify-between">
          <button
            onClick={() => onNavigate('home')}
            className="p-2 -ml-2 text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800 rounded-full transition-colors"
          >
            <ArrowLeft className="w-5 h-5" />
          </button>
          <h3 className="font-bold text-base text-slate-900 dark:text-white">Scan Retina</h3>
          <div className="w-8" />
        </div>

        {/* Upload Options Box */}
        <div className="p-6 bg-slate-50 dark:bg-slate-800/60 border-2 border-dashed border-slate-200 dark:border-slate-700 rounded-3xl text-center space-y-4">
          <div className="w-14 h-14 bg-emerald-100 dark:bg-emerald-950/80 text-emerald-600 dark:text-emerald-400 rounded-2xl mx-auto flex items-center justify-center">
            <Camera className="w-7 h-7" />
          </div>
          <div>
            <h4 className="font-bold text-base text-slate-900 dark:text-white">Select Fundus Retina Image</h4>
            <p className="text-xs text-slate-500 dark:text-slate-400 mt-0.5">
              Select or capture a fundus image for AI screening
            </p>
          </div>

          <div className="grid grid-cols-3 gap-2 pt-2">
            {sampleRetinaImages.map((img, idx) => (
              <button
                key={idx}
                onClick={() => handleSelectImage(img)}
                className={`relative rounded-xl overflow-hidden border-2 transition-all h-20 ${
                  selectedImage === img
                    ? 'border-emerald-500 ring-2 ring-emerald-500/30'
                    : 'border-slate-200 dark:border-slate-700 hover:border-emerald-400'
                }`}
              >
                <img src={img} alt={`Sample ${idx + 1}`} className="w-full h-full object-cover" />
                <span className="absolute bottom-1 right-1 px-1.5 py-0.5 bg-black/60 text-[9px] text-white rounded font-mono">
                  Sample {idx + 1}
                </span>
              </button>
            ))}
          </div>
        </div>

        {/* Image Preview Window */}
        <div className="relative rounded-2xl overflow-hidden bg-slate-100 dark:bg-slate-800 border border-slate-200 dark:border-slate-700 h-52 flex items-center justify-center">
          {selectedImage ? (
            <img src={selectedImage} alt="Preview" className="w-full h-full object-cover" />
          ) : (
            <div className="text-center text-slate-400 space-y-1">
              <ImageIcon className="w-10 h-10 mx-auto text-slate-300 dark:text-slate-600" />
              <p className="text-xs">No image selected</p>
            </div>
          )}
        </div>

        {/* Quality Check Card */}
        {selectedImage && (
          <div className="p-4 bg-slate-50 dark:bg-slate-800/80 rounded-2xl border border-slate-200 dark:border-slate-700 flex items-center gap-3">
            {isChecking ? (
              <div className="w-5 h-5 border-2 border-emerald-600 border-t-transparent rounded-full animate-spin shrink-0" />
            ) : qualityPassed ? (
              <CheckCircle2 className="w-5 h-5 text-emerald-600 dark:text-emerald-400 shrink-0" />
            ) : (
              <AlertTriangle className="w-5 h-5 text-amber-500 shrink-0" />
            )}
            <div>
              <p className="text-xs font-bold text-slate-900 dark:text-white">Image Quality Check</p>
              <p className="text-xs text-slate-500 dark:text-slate-400 mt-0.5">
                {isChecking
                  ? 'Verifying resolution, illumination & clarity...'
                  : qualityPassed
                  ? 'Optimal Clarity (Resolution 1024x1024, High Contrast)'
                  : 'Low quality detected'}
              </p>
            </div>
          </div>
        )}
      </div>

      {/* Start AI Analysis Button */}
      <button
        disabled={!selectedImage || !qualityPassed}
        onClick={() => selectedImage && onStartAnalysis(selectedImage)}
        className="w-full mt-6 py-3.5 px-4 bg-emerald-600 hover:bg-emerald-500 disabled:opacity-50 text-white font-bold text-sm rounded-2xl shadow-lg shadow-emerald-600/25 transition-all flex items-center justify-center gap-2 active:scale-98"
      >
        <Sparkles className="w-4 h-4" />
        <span>Analyze with AI</span>
      </button>
    </div>
  );
};
