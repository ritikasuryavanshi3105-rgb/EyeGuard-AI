import React, { useState } from 'react';
import { FileCode, Copy, Check, Folder, ChevronRight, X } from 'lucide-react';
import { flutterCodeFiles, FlutterCodeFile } from '../data/flutterFiles';

interface FlutterCodeViewerProps {
  onClose: () => void;
}

export const FlutterCodeViewer: React.FC<FlutterCodeViewerProps> = ({ onClose }) => {
  const [selectedFile, setSelectedFile] = useState<FlutterCodeFile>(flutterCodeFiles[0]);
  const [copied, setCopied] = useState(false);

  const categories = Array.from(new Set(flutterCodeFiles.map((f) => f.category)));

  const handleCopy = () => {
    navigator.clipboard.writeText(selectedFile.code);
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  };

  return (
    <div className="fixed inset-0 z-50 bg-slate-950/80 backdrop-blur-md flex items-center justify-center p-4 md:p-8 animate-fadeIn">
      <div className="bg-slate-900 border border-slate-800 rounded-2xl w-full max-w-6xl h-[85vh] flex flex-col shadow-2xl overflow-hidden">
        {/* Header */}
        <div className="bg-slate-950 px-6 py-4 border-b border-slate-800 flex items-center justify-between">
          <div className="flex items-center gap-3">
            <div className="p-2 bg-emerald-500/10 text-emerald-400 rounded-xl border border-emerald-500/20">
              <FileCode className="w-5 h-5" />
            </div>
            <div>
              <h2 className="text-white font-bold text-lg">Flutter Project Source Code</h2>
              <p className="text-slate-400 text-xs">Production-ready Material 3 Clean Architecture Code</p>
            </div>
          </div>
          <button
            onClick={onClose}
            className="p-2 text-slate-400 hover:text-white hover:bg-slate-800 rounded-xl transition-colors"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        {/* Workspace Body */}
        <div className="flex-1 flex overflow-hidden">
          {/* File Explorer Sidebar */}
          <div className="w-64 bg-slate-950/50 border-r border-slate-800 p-4 overflow-y-auto shrink-0">
            <div className="text-xs font-semibold text-slate-400 uppercase tracking-wider mb-3 px-2">
              Project Explorer
            </div>
            {categories.map((cat) => (
              <div key={cat} className="mb-4">
                <div className="flex items-center gap-1.5 text-slate-300 text-xs font-semibold px-2 py-1 mb-1">
                  <Folder className="w-3.5 h-3.5 text-emerald-400" />
                  <span>{cat}</span>
                </div>
                <div className="space-y-0.5 pl-2">
                  {flutterCodeFiles
                    .filter((f) => f.category === cat)
                    .map((file) => (
                      <button
                        key={file.path}
                        onClick={() => setSelectedFile(file)}
                        className={`w-full text-left px-2.5 py-1.5 rounded-lg text-xs flex items-center gap-2 transition-colors ${
                          selectedFile.path === file.path
                            ? 'bg-emerald-500/20 text-emerald-300 font-medium border border-emerald-500/30'
                            : 'text-slate-400 hover:text-slate-200 hover:bg-slate-800/50'
                        }`}
                      >
                        <ChevronRight className="w-3 h-3 text-slate-500" />
                        <span className="truncate">{file.name}</span>
                      </button>
                    ))}
                </div>
              </div>
            ))}
          </div>

          {/* Code Viewer Panel */}
          <div className="flex-1 flex flex-col bg-slate-900 overflow-hidden">
            <div className="px-6 py-3 bg-slate-950/30 border-b border-slate-800/60 flex items-center justify-between">
              <span className="text-xs font-mono text-emerald-400 font-medium">{selectedFile.path}</span>
              <button
                onClick={handleCopy}
                className="px-3 py-1.5 text-xs font-medium bg-emerald-600 hover:bg-emerald-500 text-white rounded-lg flex items-center gap-1.5 transition-colors shadow-sm"
              >
                {copied ? <Check className="w-3.5 h-3.5 text-emerald-200" /> : <Copy className="w-3.5 h-3.5" />}
                <span>{copied ? 'Copied!' : 'Copy Code'}</span>
              </button>
            </div>
            <div className="flex-1 p-6 overflow-auto font-mono text-xs text-slate-200 leading-relaxed bg-slate-950/80">
              <pre>
                <code>{selectedFile.code}</code>
              </pre>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};
