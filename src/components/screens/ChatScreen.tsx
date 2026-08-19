import React, { useState } from 'react';
import { Bot, Send, Mic, ArrowLeft } from 'lucide-react';
import { ScreenType, ChatMessage } from '../../types';
import { initialMessages } from '../../data/mockData';

interface ChatScreenProps {
  onNavigate: (screen: ScreenType) => void;
}

export const ChatScreen: React.FC<ChatScreenProps> = ({ onNavigate }) => {
  const [messages, setMessages] = useState<ChatMessage[]>(initialMessages);
  const [inputText, setInputText] = useState('');
  const [isTyping, setIsTyping] = useState(false);

  const handleSend = (textToSend?: string) => {
    const query = textToSend || inputText;
    if (!query.trim()) return;

    const userMsg: ChatMessage = {
      id: Date.now().toString(),
      sender: 'user',
      text: query,
      timestamp: new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }),
    };

    setMessages((prev) => [...prev, userMsg]);
    setInputText('');
    setIsTyping(true);

    // Simulate AI Response
    setTimeout(() => {
      let replyText =
        'EyeGuard AI analyzes retinal vascular structures, optic disc cupping, and macular integrity. For formal medical diagnosis, please consult a certified ophthalmologist.';
      let suggestions: string[] = [
        'What is Diabetic Retinopathy?',
        'How often should I scan?',
        'Recommended eye foods',
      ];

      const lower = query.toLowerCase();
      if (lower.includes('diabetic') || lower.includes('retinopathy')) {
        replyText =
          'Diabetic Retinopathy is caused by damage to the blood vessels of the retina. Early microaneurysms can be screened via regular digital fundus photography.';
      } else if (lower.includes('food') || lower.includes('diet') || lower.includes('eat')) {
        replyText =
          'Foods rich in Lutein, Zeaxanthin, Vitamin C, E, and Omega-3s (Spinach, Kale, Salmon, Citrus, Carrots) support macular and retinal health!';
      }

      const aiMsg: ChatMessage = {
        id: (Date.now() + 1).toString(),
        sender: 'ai',
        text: replyText,
        timestamp: new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }),
        suggestions,
      };

      setMessages((prev) => [...prev, aiMsg]);
      setIsTyping(false);
    }, 1000);
  };

  return (
    <div className="min-h-full bg-slate-50 dark:bg-slate-900 text-slate-900 dark:text-white flex flex-col justify-between animate-fadeIn">
      {/* Header */}
      <div className="px-5 py-3.5 bg-white dark:bg-slate-800 border-b border-slate-200 dark:border-slate-700 flex items-center justify-between sticky top-0 z-10">
        <div className="flex items-center gap-3">
          <button
            onClick={() => onNavigate('home')}
            className="p-1.5 -ml-2 text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-700 rounded-full transition-colors"
          >
            <ArrowLeft className="w-5 h-5" />
          </button>
          <div className="flex items-center gap-2">
            <div className="p-2 bg-emerald-100 dark:bg-emerald-950/80 text-emerald-600 dark:text-emerald-400 rounded-xl">
              <Bot className="w-5 h-5" />
            </div>
            <div>
              <h3 className="font-bold text-sm text-slate-900 dark:text-white">AI Health Assistant</h3>
              <p className="text-[10px] text-slate-400">Eye Care Q&A & Scan Guidance</p>
            </div>
          </div>
        </div>
      </div>

      {/* Chat Messages Body */}
      <div className="flex-1 p-5 space-y-4 overflow-y-auto max-h-[68vh]">
        {messages.map((msg) => (
          <div
            key={msg.id}
            className={`flex flex-col ${msg.sender === 'user' ? 'items-end' : 'items-start'}`}
          >
            <div
              className={`max-w-[85%] p-3.5 rounded-2xl text-xs leading-relaxed ${
                msg.sender === 'user'
                  ? 'bg-emerald-600 text-white rounded-br-none shadow-sm'
                  : 'bg-white dark:bg-slate-800 text-slate-800 dark:text-slate-200 border border-slate-200 dark:border-slate-700 rounded-bl-none shadow-sm'
              }`}
            >
              <p>{msg.text}</p>
            </div>

            {msg.suggestions && msg.suggestions.length > 0 && (
              <div className="mt-2.5 flex flex-wrap gap-1.5 max-w-[90%]">
                {msg.suggestions.map((sug, i) => (
                  <button
                    key={i}
                    onClick={() => handleSend(sug)}
                    className="px-2.5 py-1 text-[11px] bg-emerald-50 dark:bg-emerald-950/60 text-emerald-700 dark:text-emerald-300 border border-emerald-200 dark:border-emerald-800/50 rounded-full hover:bg-emerald-100 font-medium transition-colors"
                  >
                    {sug}
                  </button>
                ))}
              </div>
            )}
            <span className="text-[10px] text-slate-400 mt-1 px-1">{msg.timestamp}</span>
          </div>
        ))}

        {isTyping && (
          <div className="flex items-center gap-2 text-xs text-slate-400">
            <Bot className="w-4 h-4 text-emerald-500 animate-bounce" />
            <span>EyeGuard AI is typing...</span>
          </div>
        )}
      </div>

      {/* Input Field Bar */}
      <div className="p-3 bg-white dark:bg-slate-800 border-t border-slate-200 dark:border-slate-700">
        <form
          onSubmit={(e) => {
            e.preventDefault();
            handleSend();
          }}
          className="flex items-center gap-2"
        >
          <button
            type="button"
            onClick={() => alert('Listening for voice prompt...')}
            className="p-2.5 text-slate-400 hover:text-emerald-600 dark:hover:text-emerald-400 rounded-xl hover:bg-slate-100 dark:hover:bg-slate-700 transition-colors"
          >
            <Mic className="w-5 h-5" />
          </button>
          <input
            type="text"
            placeholder="Type symptoms or questions..."
            value={inputText}
            onChange={(e) => setInputText(e.target.value)}
            className="flex-1 px-4 py-2.5 bg-slate-100 dark:bg-slate-700/60 border border-slate-200 dark:border-slate-600 rounded-xl text-xs text-slate-900 dark:text-white focus:outline-none focus:ring-2 focus:ring-emerald-500"
          />
          <button
            type="submit"
            disabled={!inputText.trim()}
            className="p-2.5 bg-emerald-600 hover:bg-emerald-500 disabled:opacity-50 text-white rounded-xl shadow-md transition-all shrink-0"
          >
            <Send className="w-4 h-4" />
          </button>
        </form>
      </div>
    </div>
  );
};
