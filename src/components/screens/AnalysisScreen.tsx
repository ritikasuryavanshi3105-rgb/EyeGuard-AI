import React, { useEffect, useState } from 'react';
import { Loader2, CheckCircle2 } from 'lucide-react';
import { ScreenType, ScanResult } from '../../types';
import { sampleScans } from '../../data/mockData';

interface AnalysisScreenProps {
  image: string;
  onFinished: (result: ScanResult) => void;
}

export const AnalysisScreen: React.FC<AnalysisScreenProps> = ({ image, onFinished }) => {
  const [step, setStep] = useState(0);

  const steps = [
    'Image Upload & Quality Verification',
    'Preprocessing & Contrast Enhancement',
    'Macular & Optic Disc Segmentation',
    'Deep Learning Model Inference',
    'Generating AI Clinical Report',
  ];

  useEffect(() => {
    const interval = setInterval(() => {
      setStep((prev) => {
        if (prev < steps.length - 1) {
          return prev + 1;
        } else {
          clearInterval(interval);
          setTimeout(() => {
            onFinished(sampleScans[0]);
          }, 800);
          return prev;
        }
      });
    }, 900);

    return () => clearInterval(interval);
  }, [onFinished, steps.length]);

  return (
    <div className="min-h-full p-6 bg-slate-900 text-white flex flex-col justify-between items-center animate-fadeIn">
      <div className="w-full text-center space-y-2 mt-4">
        <h3 className="text-xl font-bold">AI Analysis in Progress</h3>
        <p className="text-xs text-slate-400">Deep neural network screening retinal micro-vessels</p>
      </div>

      {/* Laser Scanning Animation */}
      <div className="relative w-56 h-56 my-auto rounded-full p-2 border-4 border-emerald-500/50 shadow-2xl shadow-emerald-500/20 overflow-hidden">
        <img src={image} alt="Scanning Retina" className="w-full h-full object-cover rounded-full" />
        
        {/* Animated Scanning Laser Line */}
        <div className="absolute inset-0 bg-gradient-to-b from-transparent via-cyan-400/50 to-emerald-500/80 animate-scanLine border-b-2 border-cyan-300 shadow-lg shadow-cyan-400/80" />
      </div>

      {/* Progress Steps Card */}
      <div className="w-full max-w-md bg-slate-800/80 border border-slate-700/80 rounded-2xl p-5 space-y-4">
        <div className="w-full bg-slate-700 h-2 rounded-full overflow-hidden">
          <div
            className="bg-emerald-500 h-full transition-all duration-500"
            style={{ width: `${((step + 1) / steps.length) * 100}%` }}
          />
        </div>

        <div className="space-y-2.5">
          {steps.map((st, idx) => (
            <div key={idx} className="flex items-center gap-3 text-xs">
              {idx < step ? (
                <CheckCircle2 className="w-4 h-4 text-emerald-400 shrink-0" />
              ) : idx === step ? (
                <Loader2 className="w-4 h-4 text-emerald-400 animate-spin shrink-0" />
              ) : (
                <div className="w-4 h-4 rounded-full border border-slate-600 shrink-0" />
              )}
              <span
                className={
                  idx <= step ? 'text-slate-100 font-medium' : 'text-slate-500'
                }
              >
                {st}
              </span>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
};
