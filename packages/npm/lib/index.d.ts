export type MentionKey = 'ajourne' | 'passable' | 'assez_bien' | 'bien' | 'tres_bien';
export interface Mention { key: MentionKey; fr: string; ar: string; en: string; }
export interface Required { value: number; status: 'secured' | 'reachable' | 'impossible'; }
export interface CodeCheck { normalized: string; valid: boolean; problems: string[]; }
export interface CalendarEntry { key: string; type: 'break' | 'holiday'; start: string; end: string; ar: string; fr: string; }
export type Grade = number | string;
export function subjectAverage(marks: Grade[]): number;
export function weightedAverage(items: Array<[Grade, Grade] | { grade: Grade; coef: Grade }>): number;
export function yearAverage(s1: Grade, s2: Grade): number;
export function bacAverage(national: Grade, regional: Grade, continuous: Grade): number;
export function requiredNational(target: Grade | null | undefined, regional: Grade, continuous: Grade): Required;
export function mention(average: Grade): Mention;
export function normalizeMassarCode(text: string): string;
export function checkMassarCode(text: string): CodeCheck;
export function nextBreak(date?: Date | string): (CalendarEntry & { status: 'current' | 'upcoming' }) | null;
export const CALENDAR: CalendarEntry[];
export const MENTIONS: Array<Mention & { min: number }>;
