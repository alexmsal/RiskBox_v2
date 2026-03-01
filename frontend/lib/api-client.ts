import axios from "axios";
import { toast } from "sonner";
import { createClient } from "@/lib/supabase/client";

const apiClient = axios.create({
  baseURL: process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000/api/v1",
  headers: {
    "Content-Type": "application/json",
  },
});

apiClient.interceptors.request.use(async (config) => {
  const supabase = createClient();
  const {
    data: { session },
  } = await supabase.auth.getSession();

  if (session?.access_token) {
    config.headers.Authorization = `Bearer ${session.access_token}`;
  }

  return config;
});

apiClient.interceptors.response.use(
  (response) => response,
  async (error) => {
    const status = error.response?.status;

    if (status === 401) {
      const supabase = createClient();
      const { error: refreshError } = await supabase.auth.refreshSession();
      if (refreshError) {
        toast.error("Сессия истекла. Пожалуйста, войдите снова.");
        window.location.href = "/login";
      }
    } else if (status === 403) {
      toast.error("У вас нет прав для выполнения этого действия.");
    } else if (status >= 500) {
      toast.error("Ошибка сервера. Попробуйте позже.");
    }

    return Promise.reject(error);
  }
);

export default apiClient;
