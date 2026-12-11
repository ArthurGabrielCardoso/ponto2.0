"use client"

import React, { useEffect, useState } from "react"
import { usePathname, useRouter } from "next/navigation"
import { supabase } from "@/lib/supabase"

/**
 * Só deixa abrir o app com o login da clínica.
 *
 * Quem protege os dados de verdade é o banco (só atende quem entrou). Isto aqui
 * é para a tela: sem login, manda para /login e depois volta para onde estava.
 *
 * Páginas abertas sem login:
 * - /login, claro;
 * - /meu-ponto/<token>: o espelho que o funcionário abre no celular pelo QR.
 *   Quem prova a identidade ali é o token assinado da URL.
 */
const PAGINAS_ABERTAS = ["/login", "/meu-ponto"]

function ehPaginaAberta(caminho: string) {
  return PAGINAS_ABERTAS.some((p) => caminho === p || caminho.startsWith(`${p}/`))
}

export function ProtecaoLogin({ children }: { children: React.ReactNode }) {
  const caminho = usePathname() || "/"
  const router = useRouter()
  const aberta = ehPaginaAberta(caminho)
  const [liberado, setLiberado] = useState(false)

  useEffect(() => {
    if (aberta) return
    let cancelado = false

    const irParaLogin = () => {
      const voltar = `${window.location.pathname}${window.location.search}`
      router.replace(`/login?voltar=${encodeURIComponent(voltar)}`)
    }

    const conferir = async () => {
      if (!supabase) {
        // Sem Supabase configurado não há o que proteger nem como entrar.
        if (!cancelado) setLiberado(true)
        return
      }
      const { data, error } = await supabase.auth.getSession()
      if (cancelado) return
      if (data.session) {
        setLiberado(true)
      } else if (error) {
        // Falha de rede ao renovar o login (tablet sem internet, por exemplo):
        // não derruba a tela. Se o login tiver mesmo caído, o banco recusa.
        setLiberado(true)
      } else {
        irParaLogin()
      }
    }
    conferir()

    const assinatura = supabase?.auth.onAuthStateChange((evento) => {
      if (evento === "SIGNED_OUT") irParaLogin()
    })

    return () => {
      cancelado = true
      assinatura?.data.subscription.unsubscribe()
    }
  }, [aberta, router])

  if (aberta || liberado) return <>{children}</>

  return (
    <div className="flex items-center justify-center min-h-screen bg-gray-50">
      <div className="animate-spin rounded-full h-10 w-10 border-b-2 border-[#c69e6b]" />
    </div>
  )
}
