export interface DiaryEntry {
  id: string;
  timestamp: number;
  userMessage: string;
  aiResponse: string;
}

const STORAGE_KEY = 'instant-diary-entries';

export function saveDiaryEntry(entry: Omit<DiaryEntry, 'id'>): DiaryEntry {
  const newEntry: DiaryEntry = {
    ...entry,
    id: `entry_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
  };

  const existingEntries = getDiaryEntries();
  const updatedEntries = [newEntry, ...existingEntries];
  
  localStorage.setItem(STORAGE_KEY, JSON.stringify(updatedEntries));
  return newEntry;
}

export function getDiaryEntries(): DiaryEntry[] {
  try {
    const stored = localStorage.getItem(STORAGE_KEY);
    if (!stored) return [];
    
    const entries = JSON.parse(stored) as DiaryEntry[];
    return entries.sort((a, b) => b.timestamp - a.timestamp);
  } catch (error) {
    console.error('Failed to load diary entries:', error);
    return [];
  }
}

export function clearDiaryEntries(): void {
  localStorage.removeItem(STORAGE_KEY);
}

export function deleteDiaryEntry(id: string): void {
  const entries = getDiaryEntries();
  const filteredEntries = entries.filter(entry => entry.id !== id);
  localStorage.setItem(STORAGE_KEY, JSON.stringify(filteredEntries));
}