// Core data types for the stunt tracking system

export type AttemptType = "stunt" | "fall" | "bubble" | "tumble" | "touch" | "mess";

export interface Team {
  id: string;
  name: string;
  hitRate?: number;
  totalDeductions?: number;
  attempts?: number;
  createdAt?: number;
  updatedAt?: number;
}

export interface Attempt {
  id: string;
  teamId: string;
  type: AttemptType;
  deduction?: number;
  timestamp: number;
  notes?: string;
  createdAt?: number;
}

export interface TeamStats {
  name: string;
  hitRate?: number;
  totalDeductions?: number;
  attempts?: number;
  deductionsPerAttempt?: number;
  recentAttempts: Attempt[];
  attemptBreakdown: Record<AttemptType, number>;
}

export interface LeaderboardEntry {
  id: string;
  name: string;
  hitRate?: number;
  totalDeductions?: number;
  rank: number;
}

export interface AttemptTypeInfo {
  value: AttemptType;
  label: string;
  color: string;
  description: string;
}

export interface FirebaseError {
  code: string;
  message: string;
  details?: unknown;
}

// Constants
export const ATTEMPT_TYPES: AttemptTypeInfo[] = [
  { 
    value: "stunt", 
    label: "Stunt", 
    color: "text-green-400", 
    description: "Successful stunt completion" 
  },
  { 
    value: "fall", 
    label: "Fall", 
    color: "text-red-400", 
    description: "Stunt fall or failure" 
  },
  { 
    value: "bubble", 
    label: "Bubble", 
    color: "text-yellow-400", 
    description: "Stunt bubble or bobble" 
  },
  { 
    value: "tumble", 
    label: "Tumble Touch", 
    color: "text-orange-400", 
    description: "Tumbling touch or step" 
  },
  { 
    value: "touch", 
    label: "Touch", 
    color: "text-blue-400", 
    description: "General touch or step" 
  },
  { 
    value: "mess", 
    label: "Mess", 
    color: "text-purple-400", 
    description: "Other mistakes or issues" 
  },
] as const;

// Utility types
export type AttemptTypeValue = typeof ATTEMPT_TYPES[number]['value'];

// Form types
export interface AttemptFormData {
  teamId: string;
  type: AttemptType;
  deduction?: string;
  notes?: string;
}

export interface TeamFormData {
  name: string;
  hitRate?: string;
  totalDeductions?: string;
  attempts?: string;
}

// API response types
export interface ApiResponse<T> {
  success: boolean;
  data?: T;
  error?: string;
  message?: string;
}

// Pagination types
export interface PaginationParams {
  page: number;
  limit: number;
  sortBy?: string;
  sortOrder?: 'asc' | 'desc';
}

export interface PaginatedResponse<T> {
  data: T[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
    hasNext: boolean;
    hasPrev: boolean;
  };
}
