import { supabase } from "@/lib/supabase"

/**
 * Login da clínica no navegador (tablet e painel), feito pelo Supabase Auth
 * com e-mail e senha. A sessão fica guardada no aparelho e se renova sozinha.
 */

/** Token do login atual, para as rotas /api conferirem quem está chamando. */
export async function obterTokenDeAcesso(): Promise<string | null> {
  if (!supabase) return null
  const { data } = await supabase.auth.getSession()
  return data.session?.access_token ?? null
}

/** fetch que manda o login junto. Use nas chamadas às rotas /api protegidas. */
export async function fetchAutenticado(url: string, init: RequestInit = {}): Promise<Response> {
  const token = await obterTokenDeAcesso()
  const headers = new Headers(init.headers)
  if (token) headers.set("Authorization", `Bearer ${token}`)
  return fetch(url, { ...init, headers })
}

/** Marca de acesso ao painel, lida pelo middleware. Não é o login em si. */
export function marcarAcessoAoPainel() {
  document.cookie = "authenticated=true; path=/; max-age=86400; samesite=lax" // 24 horas
  localStorage.setItem("authenticated", "true")
}

/**
 * Sai do login neste aparelho. Depois disso o tablet para de bater ponto até
 * alguém entrar de novo, então só é usado de propósito.
 */
export async function sairDoAparelho() {
  document.cookie = "authenticated=; expires=Thu, 01 Jan 1970 00:00:00 UTC; path=/;"
  localStorage.removeItem("authenticated")
  if (supabase) await supabase.auth.signOut()
}
