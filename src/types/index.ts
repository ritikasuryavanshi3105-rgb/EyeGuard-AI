export type ScreenType =
  | 'splash'
  | 'login'
  | 'signup'
  | 'home'
  | 'scan'
  | 'analysis'
  | 'prediction'
  | 'report'
  | 'history'
  | 'chat'
  | 'profile';

export type DiseaseSeverity = 'normal' | 'mild' | 'moderate' | 'severe';

export interface ScanResult {
  id: string;
  diseaseName: string;
  confidencePercentage: number;
  severity: DiseaseSeverity;
  summary: string;
  scanDate: string;
  imageUrl: string;
  findings: string[];
  recommendations: string[];
  foodsToEat: string[];
  foodsToAvoid: string[];
  lifestyleTips: string[];
}

export interface UserProfile {
  id: string;
  name: string;
  email: string;
  phone: string;
  avatarUrl: string;
  totalScans: number;
  healthScore: number;
  darkModeEnabled: boolean;
  notificationsEnabled: boolean;
}

export interface ChatMessage {
  id: string;
  sender: 'user' | 'ai';
  text: string;
  timestamp: string;
  suggestions?: string[];
}
