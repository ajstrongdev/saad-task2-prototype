export type User = {
  id: number;
  email: string;
  error?: string;
};

export const API_URL = import.meta.env.VITE_API_URL ?? "";
