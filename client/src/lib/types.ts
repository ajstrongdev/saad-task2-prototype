export type User = {
  id: number;
  email: string;
  error?: string;
};

export type AttendanceRecord = {
  id: number;
  module: string;
  classType: string;
  startTime: string;
  endTime: string;
  present: boolean;
};

export type ClassRecord = Pick<
  AttendanceRecord,
  "id" | "module" | "classType" | "startTime" | "endTime"
>;

export const API_URL = import.meta.env.VITE_API_URL ?? "";
