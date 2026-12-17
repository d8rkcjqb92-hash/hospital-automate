import { useEffect, useRef, useState } from "react"
import { useLanguage } from "../../assets/context/LanguageContext.jsx"
import api from "../../services/api.js"

// ─── constants ───────────────────────────────────────────────────────────────

const SUGGESTIONS = [
  "Show my upcoming appointments.",
  "Find an available doctor.",
  "What is my current billing status?",
  "How can I book an appointment?",
  "What departments are available?",
]

function getHospitalId() {
  try {
    const saved = JSON.parse(localStorage.getItem("selectedHospital") || "null")
    const id = saved && typeof saved === "object" ? saved.id : saved
    return id && /^\d+$/.test(String(id)) ? Number(id) : null
  } catch {
    return null
  }
}

// What to tell the user when the chat request fails: sign-in problems, a
// backend that is down, or the server's own explanation (e.g. no hospital).
// English text; the caller translates it to the selected language.
function chatErrorMessage(error) {
  if (error?.status === 401) return "Please sign in to use the AI assistant."
  if (error?.isNetworkError || !error?.status) {
    return "I can't reach the hospital server right now. Please try again in a moment."
  }
  return error.message || "Sorry, something went wrong. Please try again."
}

// ─── RobotAvatar ─────────────────────────────────────────────────────────────

function RobotAvatar({ size = 36 }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 36 36"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
      aria-hidden="true"
    >
      {/* Antenna */}
      <line x1="18" y1="6" x2="18" y2="10" stroke="#7ec4ca" strokeWidth="1.5" strokeLinecap="round" />
      <circle cx="18" cy="4.5" r="2.5" fill="#46a5ae" />
      {/* Head */}
      <rect x="6" y="10" width="24" height="19" rx="5" fill="#afdde0" />
      {/* Visor */}
      <rect x="9" y="14" width="18" height="8" rx="3" fill="#186d79" />
      {/* Eyes */}
      <circle cx="13.5" cy="18" r="2.2" fill="#7ec4ca" />
      <circle cx="22.5" cy="18" r="2.2" fill="#7ec4ca" />
      {/* Eye shine */}
      <circle cx="14.2" cy="17.2" r="0.8" fill="white" opacity="0.85" />
      <circle cx="23.2" cy="17.2" r="0.8" fill="white" opacity="0.85" />
      {/* Mouth */}
      <rect x="13" y="23.5" width="10" height="2.5" rx="1.25" fill="#186d79" />
      {/* Side ears */}
      <rect x="2" y="17" width="4" height="6" rx="2" fill="#7ec4ca" />
      <rect x="30" y="17" width="4" height="6" rx="2" fill="#7ec4ca" />
    </svg>
  )
}

// ─── ChatMessage ─────────────────────────────────────────────────────────────

function ChatMessage({ message }) {
  const isUser = message.role === "user"
  const time = message.time.toLocaleTimeString("en-GB", { hour: "2-digit", minute: "2-digit" })

  return (
    <div className={`flex gap-2.5 ${isUser ? "flex-row-reverse" : ""}`}>
      {!isUser && (
        <div
          className="flex size-7 shrink-0 items-center justify-center rounded-full"
          style={{ background: "linear-gradient(135deg,#258893,#186d79)" }}
        >
          <RobotAvatar size={18} />
        </div>
      )}
      <div className={`flex max-w-[72%] flex-col gap-1 ${isUser ? "items-end" : "items-start"}`}>
        <div
          className="rounded-2xl px-3.5 py-2.5"
          style={
            isUser
              ? { background: "linear-gradient(135deg,#258893,#186d79)", borderRadius: "16px 16px 4px 16px" }
              : {
                  background: "rgba(255,255,255,0.1)",
                  border: "1px solid rgba(174,221,224,0.12)",
                  borderRadius: "4px 16px 16px 16px",
                }
          }
        >
          <p className="text-[13px] leading-relaxed whitespace-pre-line text-white">{message.text}</p>
        </div>
        <span className="text-[10px] text-brand-400">{time}</span>
      </div>
    </div>
  )
}

// ─── SuggestionChips ─────────────────────────────────────────────────────────

function SuggestionChips({ onSelect }) {
  const { t } = useLanguage()
  return (
    <div className="px-4 pb-3">
      <p className="mb-2 text-[11px] font-medium uppercase tracking-wide text-brand-400">{t("Quick questions")}</p>
      <div className="flex flex-wrap gap-1.5">
        {SUGGESTIONS.map((question) => t(question)).map((s) => (
          <button
            key={s}
            type="button"
            onClick={() => onSelect(s)}
            className="rounded-full px-3 py-1 text-[11px] font-medium text-brand-200 transition-colors hover:bg-white/15 hover:text-white"
            style={{ background: "rgba(255,255,255,0.08)", border: "1px solid rgba(174,221,224,0.15)" }}
          >
            {s}
          </button>
        ))}
      </div>
    </div>
  )
}

// ─── ChatWindow ──────────────────────────────────────────────────────────────

function ChatWindow({ onMinimize, onClose }) {
  // The header's English/हिंदी switch: widget text and replies both follow it.
  const { language, t } = useLanguage()
  const [messages, setMessages] = useState([])
  const [inputValue, setInputValue] = useState("")
  const [showSuggestions, setShowSuggestions] = useState(true)
  const [isLoading, setIsLoading] = useState(false)
  const [conversationId, setConversationId] = useState(null)
  const messagesEndRef = useRef(null)

  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: "smooth" })
  }, [messages])

  const addUserMessage = (text) => {
    setMessages((prev) => [...prev, { id: Date.now(), role: "user", text, time: new Date() }])
  }

  const addAssistantMessage = (text) => {
    setMessages((prev) => [...prev, { id: Date.now() + 1, role: "assistant", text, time: new Date() }])
  }

  const sendToApi = async (text) => {
    const hospitalId = getHospitalId()
    setIsLoading(true)
    try {
      const body = { message: text, language }
      if (hospitalId) body.hospital_id = hospitalId
      if (conversationId) body.conversation_id = conversationId

      const data = await api.chatbot.chat(body)
      // The server starts a new conversation when the old one was deleted or
      // belongs to another hospital; follow it.
      if (data.conversation_id) setConversationId(data.conversation_id)
      addAssistantMessage(data.reply || t("Sorry, I couldn't generate a response. Please try again."))
    } catch (error) {
      addAssistantMessage(t(chatErrorMessage(error)))
    } finally {
      setIsLoading(false)
    }
  }

  const handleSuggestion = (text) => {
    addUserMessage(text)
    setShowSuggestions(false)
    sendToApi(text)
  }

  const handleSend = () => {
    const text = inputValue.trim()
    if (!text || isLoading) return
    addUserMessage(text)
    setInputValue("")
    setShowSuggestions(false)
    sendToApi(text)
  }

  const handleKeyDown = (e) => {
    if (e.key === "Enter" && !e.shiftKey) {
      e.preventDefault()
      handleSend()
    }
  }

  return (
    <div
      role="dialog"
      aria-label={t("Hospital Automate AI Assistant")}
      aria-modal="false"
      className="fixed right-6 bottom-24 z-50 flex w-[380px] max-w-[calc(100vw-2rem)] flex-col overflow-hidden rounded-2xl"
      style={{
        background: "linear-gradient(180deg,#154a53 0%,#0b272d 100%)",
        border: "1px solid rgba(174,221,224,0.15)",
        boxShadow: "0 24px 64px -12px rgba(0,0,0,0.5),0 0 0 1px rgba(174,221,224,0.08)",
      }}
    >
      {/* Header */}
      <div
        className="flex items-center gap-3 px-4 py-3"
        style={{
          background: "rgba(255,255,255,0.05)",
          borderBottom: "1px solid rgba(174,221,224,0.1)",
        }}
      >
        <div className="relative shrink-0">
          <div
            className="flex size-10 items-center justify-center rounded-full"
            style={{ background: "linear-gradient(135deg,#258893,#186d79)" }}
          >
            <RobotAvatar size={28} />
          </div>
          <span
            className="absolute -right-0.5 -bottom-0.5 size-3 rounded-full border-2 bg-green-500"
            style={{ borderColor: "#154a53" }}
            aria-label={t("Online")}
          />
        </div>
        <div className="min-w-0 flex-1">
          <p className="text-[13px] font-semibold leading-tight text-white">Hospital Automate AI</p>
          <p className="text-[11px] text-brand-300">{t("Your Hospital Assistant")}</p>
        </div>
        <button
          type="button"
          onClick={onMinimize}
          className="rounded-lg p-1.5 text-brand-300 transition-colors hover:bg-white/10 hover:text-white"
          aria-label={t("Minimize chat")}
        >
          <svg width="14" height="14" viewBox="0 0 14 14" fill="none" aria-hidden="true">
            <path d="M2 7h10" stroke="currentColor" strokeWidth="2" strokeLinecap="round" />
          </svg>
        </button>
        <button
          type="button"
          onClick={onClose}
          className="rounded-lg p-1.5 text-brand-300 transition-colors hover:bg-white/10 hover:text-white"
          aria-label={t("Close chat")}
        >
          <svg width="14" height="14" viewBox="0 0 14 14" fill="none" aria-hidden="true">
            <path d="M2 2l10 10M12 2L2 12" stroke="currentColor" strokeWidth="2" strokeLinecap="round" />
          </svg>
        </button>
      </div>

      {/* Messages */}
      <div
        className="flex flex-col gap-3 overflow-y-auto px-4 py-4 [scrollbar-color:rgba(174,221,224,0.2)_transparent] [scrollbar-width:thin]"
        style={{ maxHeight: "340px", minHeight: "200px" }}
      >
        {/* Welcome bubble — always visible */}
        <div className="flex gap-2.5">
          <div
            className="flex size-7 shrink-0 items-center justify-center rounded-full"
            style={{ background: "linear-gradient(135deg,#258893,#186d79)" }}
          >
            <RobotAvatar size={18} />
          </div>
          <div
            className="rounded-2xl px-3.5 py-2.5"
            style={{
              background: "rgba(255,255,255,0.1)",
              border: "1px solid rgba(174,221,224,0.12)",
              borderRadius: "4px 16px 16px 16px",
            }}
          >
            <p className="text-[13px] leading-relaxed text-white">
              👋 {t("Hello! Welcome to Hospital Automate.")}
            </p>
            <p className="mt-1 text-[13px] leading-relaxed text-brand-200">{t("How can I help you today?")}</p>
          </div>
        </div>

        {messages.map((msg) => (
          <ChatMessage key={msg.id} message={msg} />
        ))}
        {isLoading && (
          <div className="flex gap-2.5">
            <div
              className="flex size-7 shrink-0 items-center justify-center rounded-full"
              style={{ background: "linear-gradient(135deg,#258893,#186d79)" }}
            >
              <RobotAvatar size={18} />
            </div>
            <div
              className="flex items-center gap-1.5 rounded-2xl px-3.5 py-3"
              style={{
                background: "rgba(255,255,255,0.1)",
                border: "1px solid rgba(174,221,224,0.12)",
                borderRadius: "4px 16px 16px 16px",
              }}
              aria-label={t("AI is typing")}
            >
              {[0, 1, 2].map((i) => (
                <span
                  key={i}
                  className="size-1.5 rounded-full bg-brand-300 opacity-60"
                  style={{ animation: `pulse 1.2s ${i * 0.2}s infinite` }}
                />
              ))}
            </div>
          </div>
        )}
        <div ref={messagesEndRef} />
      </div>

      {/* Suggestions */}
      {showSuggestions && <SuggestionChips onSelect={handleSuggestion} />}

      {/* Input */}
      <div
        className="flex items-center gap-2 px-3 py-3"
        style={{ borderTop: "1px solid rgba(174,221,224,0.1)", background: "rgba(0,0,0,0.15)" }}
      >
        <input
          type="text"
          value={inputValue}
          onChange={(e) => setInputValue(e.target.value)}
          onKeyDown={handleKeyDown}
          placeholder={t("Ask anything about your hospital…")}
          className="flex-1 rounded-full bg-white/10 px-4 py-2 text-[13px] text-white placeholder-brand-400 outline-none ring-1 ring-brand-700/60 transition-all focus:ring-brand-500"
          aria-label={t("Type your message")}
        />
        <button
          type="button"
          onClick={handleSend}
          disabled={!inputValue.trim() || isLoading}
          className="flex size-9 shrink-0 items-center justify-center rounded-full transition-all hover:brightness-110 active:scale-95 disabled:opacity-40"
          style={{ background: "linear-gradient(135deg,#258893,#186d79)" }}
          aria-label={t("Send message")}
        >
          <svg width="16" height="16" viewBox="0 0 16 16" fill="none" aria-hidden="true">
            <path d="M14.5 8L2 1.5l2.5 6.5-2.5 6.5L14.5 8z" fill="white" />
          </svg>
        </button>
      </div>
    </div>
  )
}

// ─── HospitalChatbot (public export) ─────────────────────────────────────────

export default function HospitalChatbot() {
  const { t } = useLanguage()
  const [isOpen, setIsOpen] = useState(false)
  const [isMinimized, setIsMinimized] = useState(false)

  const open = () => { setIsOpen(true); setIsMinimized(false) }
  const close = () => { setIsOpen(false); setIsMinimized(false) }
  const toggle = () => (isOpen ? close() : open())

  return (
    <>
      {/* Full chat window */}
      {isOpen && !isMinimized && (
        <ChatWindow onMinimize={() => setIsMinimized(true)} onClose={close} />
      )}

      {/* Minimized pill */}
      {isOpen && isMinimized && (
        <button
          type="button"
          onClick={() => setIsMinimized(false)}
          className="fixed right-6 bottom-24 z-50 flex items-center gap-2 rounded-full px-4 py-2 shadow-xl transition-all hover:scale-105 active:scale-95"
          style={{
            background: "linear-gradient(135deg,#258893,#186d79)",
            border: "1px solid rgba(174,221,224,0.2)",
          }}
          aria-label={t("Expand Hospital Automate AI chat")}
        >
          <RobotAvatar size={20} />
          <span className="text-[13px] font-medium text-white">Hospital Automate AI</span>
          <span className="size-2 rounded-full bg-green-400" aria-hidden="true" />
        </button>
      )}

      {/* Floating launcher */}
      <button
        type="button"
        onClick={toggle}
        className="fixed right-6 bottom-6 z-50 flex size-14 items-center justify-center rounded-full transition-all hover:scale-110 active:scale-95"
        style={{
          background: "linear-gradient(135deg,#258893 0%,#186d79 50%,#155964 100%)",
          boxShadow: "0 8px 32px rgba(21,89,100,0.5),0 0 0 3px rgba(174,221,224,0.18)",
        }}
        aria-label={t(isOpen ? "Close AI assistant" : "Open AI assistant")}
        aria-expanded={isOpen}
      >
        {isOpen ? (
          <svg width="22" height="22" viewBox="0 0 22 22" fill="none" aria-hidden="true">
            <path d="M3 3l16 16M19 3L3 19" stroke="white" strokeWidth="2.5" strokeLinecap="round" />
          </svg>
        ) : (
          <RobotAvatar size={32} />
        )}
        {!isOpen && (
          <span
            className="absolute -top-0.5 -right-0.5 size-3.5 rounded-full border-2 bg-green-500"
            style={{ borderColor: "#186d79" }}
            aria-hidden="true"
          />
        )}
      </button>
    </>
  )
}
