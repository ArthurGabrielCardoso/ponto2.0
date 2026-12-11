import { NextRequest, NextResponse } from "next/server"
import { createClient } from "@supabase/supabase-js"

/**
 * Confere, numa rota /api, se quem chamou está com o login da clínica.
 *
 * O navegador manda o token no cabeçalho Authorization (ver fetchAutenticado em
 * lib/auth-cliente.ts) e aqui ele é validado no Supabase Auth.
 *
 * Devolve null quando está tudo certo, ou a resposta 401 para a rota devolver:
 *
 *   const negado = await exigirLogin(request)
 *   if (negado) return negado
 */
export async function exigirLogin(request: NextRequest): Promise<NextResponse | null> {
  const cabecalho = request.headers.get("authorization") || ""
  const token = cabecalho.toLowerCase().startsWith("bearer ") ? cabecalho.slice(7).trim() : ""
  if (!token) {
    return NextResponse.json({ erro: "Entre com o login da clínica" }, { status: 401 })
  }

  const url = process.env.NEXT_PUBLIC_SUPABASE_URL || ""
  const chavePublica = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || ""
  if (!url || !chavePublica) {
    return NextResponse.json({ erro: "Supabase não configurado" }, { status: 500 })
  }

  try {
    const cliente = createClient(url, chavePublica, {
      auth: { persistSession: false, autoRefreshToken: false },
    })
    const { data, error } = await cliente.auth.getUser(token)
    if (error || !data.user) {
      return NextResponse.json({ erro: "Login inválido ou vencido" }, { status: 401 })
    }
    return null
  } catch {
    return NextResponse.json({ erro: "Não foi possível conferir o login" }, { status: 503 })
  }
}
