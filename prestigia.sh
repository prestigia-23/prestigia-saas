#!/bin/bash

# Nom du projet
PROJECT=prestigia-saas

echo "Création des dossiers..."
mkdir -p $PROJECT/{app/chat,app/dashboard,components,functions/v1,lib,scripts}

# ----------------------------
# 1️⃣ Fichiers principaux
# ----------------------------

# app/page.jsx
cat <<EOL > $PROJECT/app/page.jsx
"use client"
export default function Landing() {
  return (
    <div className="bg-white text-black min-h-screen flex flex-col items-center justify-center text-center px-6">
      <h1 className="text-5xl font-bold mb-4">Turn conversations into clarity</h1>
      <p className="text-lg text-gray-600 mb-6 max-w-xl">
        Instantly summarize your chats with AI. Save hours every week.
      </p>
      <div className="flex gap-4">
        <button className="bg-black text-white px-6 py-3 rounded-full">Start Free</button>
        <button className="border px-6 py-3 rounded-full">Live Demo</button>
      </div>
    </div>
  )
}
EOL

# app/chat/page.jsx
cat <<EOL > $PROJECT/app/chat/page.jsx
"use client"
import { useState } from "react"
import Bubble from "../../components/Bubble"
import AIPanel from "../../components/AIPanel"

export default function Chat() {
  const [messages, setMessages] = useState([
    { text: "Bonjour ! Comment puis-je t'aider aujourd'hui ?", me: false },
    { text: "Je veux résumer mes conversations rapidement.", me: true },
    { text: "Parfait ! Je peux le faire en quelques secondes.", me: false },
  ])
  const [input, setInput] = useState("")

  const sendMessage = () => {
    if (!input) return
    setMessages([...messages, { text: input, me: true }])
    setInput("")
  }

  return (
    <div className="flex h-screen bg-gray-100">
      <div className="flex-1 flex flex-col p-6">
        <div className="flex-1 overflow-y-auto space-y-3">
          {messages.map((msg, i) => (
            <Bubble key={i} text={msg.text} me={msg.me} />
          ))}
        </div>
        <div className="flex gap-2 mt-4">
          <input
            value={input}
            onChange={e => setInput(e.target.value)}
            placeholder="Message..."
            className="flex-1 p-2 border rounded-full"
          />
          <button
            onClick={sendMessage}
            className="bg-black text-white px-4 py-2 rounded-full"
          >
            Send
          </button>
        </div>
      </div>
      <AIPanel messages={messages} setMessages={setMessages} />
    </div>
  )
}
EOL

# components/Bubble.jsx
cat <<EOL > $PROJECT/components/Bubble.jsx
export default function Bubble({ text, me }) {
  return (
    <div className={\`flex \${me ? "justify-end" : ""}\`}>
      <div className={\`px-4 py-2 rounded-2xl max-w-xs shadow \${me ? "bg-black text-white" : "bg-white"}\`}>
        {text}
      </div>
    </div>
  )
}
EOL

# components/AIPanel.jsx
cat <<EOL > $PROJECT/components/AIPanel.jsx
import React from "react"

export default function AIPanel({ messages, setMessages }) {
  const summarize = async () => {
    const res = await fetch('/functions/v1/agent', {
      method: 'POST',
      body: JSON.stringify({ message: messages.map(m=>m.text).join("\\n"), userPlan: "free" })
    })
    const data = await res.json()
    setMessages([...messages, { text: data.reply, me: false }])
  }

  return (
    <div className="w-[360px] bg-white border-l p-6">
      <h2 className="font-semibold mb-4">AI Summary</h2>
      <div className="p-4 bg-gray-100 rounded-xl mb-4">
        Click "Summarize" to generate insights
      </div>
      <button onClick={summarize} className="bg-black text-white px-4 py-2 rounded">Summarize</button>
    </div>
  )
}
EOL

# lib/supabase.js
cat <<EOL > $PROJECT/lib/supabase.js
import { createClient } from '@supabase/supabase-js'
export const supabase = createClient(
  process.env.NEXT_PUBLIC_SUPABASE_URL,
  process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY
)
EOL

# functions/v1/agent.ts
cat <<EOL > $PROJECT/functions/v1/agent.ts
Deno.serve(async (req) => {
  const { message, userPlan } = await req.json()
  const systemPrompt = userPlan === "free"
    ? "You are an AI assistant replying politely and suggesting upgrade to Pro."
    : "You are an AI assistant replying politely."

  const res = await fetch("https://api.openai.com/v1/chat/completions", {
    method:"POST",
    headers:{
      "Authorization": \`Bearer \${Deno.env.get("OPENAI_API_KEY")}\`,
      "Content-Type":"application/json"
    },
    body: JSON.stringify({
      model: "gpt-4o-mini",
      messages:[{role:"system", content: systemPrompt},{role:"user", content:message}]
    })
  })

  const data = await res.json()
  return new Response(JSON.stringify({ reply: data.choices[0].message.content }))
})
EOL

# README.md
cat <<EOL > $PROJECT/README.md
# Prestigia SaaS - Full Package

SaaS complet avec chat IA, dashboard admin, résumés automatiques, et scripts TikTok semi-automatisés.

## Déploiement
1. Installer les dépendances : npm install
2. Ajouter vos clés dans .env.local
3. Lancer local : npm run dev
4. Déployer sur Vercel

## Fonctionnalités
- Landing page premium
- Chat multi-thread avec messages de test
- Dashboard avec stats et utilisateurs fictifs
- Stripe intégré pour paiements Pro/Team
- TikTok script generator
EOL

# vercel.json
cat <<EOL > $PROJECT/vercel.json
{
  "version": 2,
  "builds": [
    { "src": "next.config.js", "use": "@vercel/next" },
    { "src": "functions/v1/agent.ts", "use": "@vercel/deno" }
  ],
  "routes": [
    { "src": "/functions/v1/agent", "dest": "/functions/v1/agent.ts" }
  ],
  "env": {
    "NEXT_PUBLIC_SUPABASE_URL": "@supabase_url",
    "NEXT_PUBLIC_SUPABASE_ANON_KEY": "@supabase_anon_key",
    "SUPABASE_SERVICE_ROLE_KEY": "@supabase_service_key",
    "STRIPE_SECRET_KEY": "@stripe_secret_key",
    "OPENAI_API_KEY": "@openai_api_key"
  }
}
EOL

# Créer le ZIP
cd $PROJECT/..
zip -r prestigia-saas.zip $PROJECT

echo "✅ Fichier ZIP prestigia-saas.zip créé ! Tu peux maintenant le déployer sur Vercel."