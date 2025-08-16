import { initializeApp, getApps, FirebaseApp } from "firebase/app";
import { getFirestore, Firestore } from "firebase/firestore";
import { getAnalytics, Analytics, isSupported } from "firebase/analytics";

// Firebase configuration type
interface FirebaseConfig {
  apiKey: string;
  authDomain: string;
  projectId: string;
  storageBucket: string;
  messagingSenderId: string;
  appId: string;
}

// Validate environment variables
function validateFirebaseConfig(): FirebaseConfig {
  const requiredVars = [
    'NEXT_PUBLIC_FIREBASE_API_KEY',
    'NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN',
    'NEXT_PUBLIC_FIREBASE_PROJECT_ID',
    'NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET',
    'NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID',
    'NEXT_PUBLIC_FIREBASE_APP_ID'
  ];

  const missingVars = requiredVars.filter(varName => !process.env[varName]);
  
  if (missingVars.length > 0) {
    throw new Error(
      `Missing required Firebase environment variables: ${missingVars.join(', ')}\n` +
      'Please check your .env.local file and ensure all Firebase configuration values are set.'
    );
  }

  return {
    apiKey: process.env.NEXT_PUBLIC_FIREBASE_API_KEY!,
    authDomain: process.env.NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN!,
    projectId: process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID!,
    storageBucket: process.env.NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET!,
    messagingSenderId: process.env.NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID!,
    appId: process.env.NEXT_PUBLIC_FIREBASE_APP_ID!,
  };
}

// Initialize Firebase
let app: FirebaseApp;
let analytics: Analytics | null = null;

try {
  const config = validateFirebaseConfig();
  
  if (getApps().length === 0) {
    app = initializeApp(config);
  } else {
    app = getApps()[0]!;
  }

  // Initialize Analytics if supported
  if (typeof window !== 'undefined') {
    isSupported().then(yes => yes ? getAnalytics(app) : null).then(analyticsInstance => {
      analytics = analyticsInstance;
    }).catch(() => {
      // Analytics not available, continue without it
    });
  }
} catch (error) {
  console.error('Failed to initialize Firebase:', error);
  throw error;
}

// Export Firestore instance
export const db: Firestore = getFirestore(app);

// Export Analytics instance (may be null if not supported)
export const analyticsInstance = analytics;

// Export app instance for other Firebase services
export const firebaseApp = app;

