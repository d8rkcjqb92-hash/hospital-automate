import { useEffect, useRef, useState } from "react"
import { Headset, History, Minus, Square, SquarePen, X } from "lucide-react"
import { useLanguage } from "../../assets/context/LanguageContext.jsx"
import { SupportCard } from "./ChatCards.jsx"
import ChatHistory from "./ChatHistory.jsx"
import ChatMessages from "./ChatMessages.jsx"
import { RobotAvatar } from "./RobotAvatar.jsx"

const MESSAGE_MAX_LENGTH = 2000
const PATIENT_QUESTIONS = [
  "Show my upcoming appointments.",
  "Find an available doctor.",
  "What is my current billing status?",
  "How can I book an appointment?",
  "What departments are available?",
]
const STAFF_QUESTIONS = ["Show today's appointments", "Find an available doctor.", "What departments are available?"]

const HEADER_BUTTON =
  "flex size-9 items-center justify-center rounded-lg text-brand-300 transition-colors hover:bg-white/10 hover:text-white aria-pressed:bg-white/15 aria-pressed:text-white"

function Chips({ label, questions, onSelect }) {
  return (
    <div>
      {label && <p className="mb-2 text-[11px] font-medium tracking-wide text-brand-400 uppercase">{label}</p>}
      <div className="flex flex-wrap gap-1.5">
        {questions.map((question) => (
          <button
            key={question}
            type="button"
            onClick={() => onSelect(question)}
            className="rounded-full px-3 py-1.5 text-left text-xs font-medium text-brand-200 transition-colors hover:bg-white/15 hover:text-white"
            style={{ background: "rgba(255,255,255,0.08)", border: "1px solid rgba(174,221,224,0.15)" }}
          >
            {question}
          </button>
        ))}
      </div>
    </div>
  )
}

function Header({ isOnline, isHistoryOpen, isSupportOpen, onHistory, onSupport, onNew, onMinimize, onClose }) {
  const { t } = useLanguage()
  const buttons = [
    { label: "Chat history", icon: History, onClick: onHistory, pressed: isHistoryOpen },
    { label: "New chat", icon: SquarePen, onClick: onNew },
    { label: "Talk to a person", icon: Headset, onClick: onSupport, pressed: isSupportOpen },
    { label: "Minimize chat", icon: Minus, onClick: onMinimize },
    { label: "Close chat", icon: X, onClick: onClose },
  ]
  return (
    <header className="flex items-center gap-2 border-b border-brand-200/10 bg-white/5 px-3 py-2.5">
      <div className="relative shrink-0">
        <div className="flex size-9 items-center justify-center rounded-full" style={{ background: "linear-gradient(135deg,#258893,#186d79)" }}>
          <RobotAvatar size={25} />
        </div>
        {/* Shown only when the server has said the assistant is running. */}
        {isOnline && (
          <span role="img" aria-label={t("Online")} className="absolute -right-0.5 -bottom-0.5 size-3 rounded-full border-2 border-[#154a53] bg-green-500" />
        )}
      </div>
      <div className="min-w-0 flex-1">
        <p className="truncate text-[13px] leading-tight font-semibold text-white">Hospital Automate AI</p>
        <p className="truncate text-[11px] text-brand-300">{t("Your Hospital Assistant")}</p>
      </div>
      <div className="flex shrink-0">
        {buttons.map(({ label, icon: Icon, onClick, pressed }) => (
          <button key={label} type="button" onClick={onClick} aria-label={t(label)} title={t(label)} aria-pressed={pressed} className={HEADER_BUTTON}>
            <Icon size={16} aria-hidden="true" />
          </button>
        ))}
      </div>
    </header>
  )
}

function Composer({ phase, isDisabled, draft, onDraft, onSend, onStop, inputRef }) {
  const { t } = useLanguage()
  const isBusy = phase !== "idle"
  const submit = () => {
    const question = draft.trim()
    if (!question || isBusy || isDisabled) return
    onDraft("")
    onSend(question)
  }
  const onKeyDown = (e) => {
    // Enter also confirms a word in Hindi keyboards (isComposing): don't send then.
    if (e.key !== "Enter" || e.shiftKey || e.nativeEvent.isComposing) return
    e.preventDefault()
    submit()
  }
  return (
    <div className="flex items-end gap-2 border-t border-brand-200/10 bg-black/15 px-3 pt-3 pb-[max(0.75rem,env(safe-area-inset-bottom))]">
      <textarea
        ref={inputRef}
        rows={1}
        value={draft}
        maxLength={MESSAGE_MAX_LENGTH}
        onChange={(e) => onDraft(e.target.value)}
        onKeyDown={onKeyDown}
        placeholder={t("Ask anything about your hospital…")}
        aria-label={t("Type your message")}
        // 16px on phones: iOS Safari zooms the page into smaller fields.
        className="field-sizing-content max-h-28 min-h-9 min-w-0 flex-1 resize-none rounded-[18px] bg-white/10 px-4 py-2 text-base leading-5 text-white placeholder-brand-400 ring-1 ring-brand-700/60 outline-none focus:ring-brand-500 sm:text-[13px]"
      />
      {isBusy ? (
        <button
          type="button"
          onClick={onStop}
          disabled={phase === "stopping"}
          className="flex size-9 shrink-0 items-center justify-center rounded-full bg-white/15 text-white hover:bg-white/25 disabled:opacity-40"
          aria-label={t("Stop reply")}
        >
          <Square size={14} fill="currentColor" aria-hidden="true" />
        </button>
      ) : (
        <button
          type="button"
          onClick={submit}
          disabled={!draft.trim() || isDisabled}
          className="flex size-9 shrink-0 items-center justify-center rounded-full transition-all hover:brightness-110 active:scale-95 disabled:opacity-40"
          style={{ background: "linear-gradient(135deg,#258893,#186d79)" }}
          aria-label={t("Send message")}
        >
          <svg width="16" height="16" viewBox="0 0 16 16" fill="none" aria-hidden="true">
            <path d="M14.5 8L2 1.5l2.5 6.5-2.5 6.5L14.5 8z" fill="white" />
          </svg>
        </button>
      )}
    </div>
  )
}

/**
 * Full screen on phones; a panel in the corner from 640px. History is a
 * column beside the chat when there is room, and takes its place on phones.
 */
export default function ChatWindow({ session, status, isPatient, draft, onDraft, onMinimize, onClose }) {
  const { t } = useLanguage()
  const { chat, phase, isOpening, openError, send, retry, stop, newChat, open, loadOlder } = session
  const [isHistoryOpen, setIsHistoryOpen] = useState(false)
  const [isSupportOpen, setIsSupportOpen] = useState(false)
  const inputRef = useRef(null)

  useEffect(() => inputRef.current?.focus(), [])

  const isWide = () => window.matchMedia?.("(min-width: 640px)").matches ?? true
  // On phones the opened page would stay hidden behind the full-screen chat.
  const onNavigate = () => !isWide() && onMinimize()
  const leaveHistory = () => !isWide() && setIsHistoryOpen(false)
  const startNew = () => {
    newChat()
    setIsSupportOpen(false)
    leaveHistory()
    inputRef.current?.focus()
  }
  const onKeyDown = (e) => {
    if (e.key === "Escape") onMinimize()
  }

  const last = chat.messages.at(-1)
  const followUps = phase === "idle" && last?.role === "assistant" ? last.suggestions || [] : []
  const isOff = status?.enabled === false

  return (
    <div
      role="dialog"
      aria-label={t("Hospital Automate AI Assistant")}
      aria-modal="false"
      onKeyDown={onKeyDown}
      className={`fixed inset-0 z-50 flex h-dvh flex-col overflow-hidden pt-[env(safe-area-inset-top)] sm:inset-auto sm:right-6 sm:bottom-24 sm:h-[min(640px,calc(100dvh-7.5rem))] sm:max-w-[calc(100vw-3rem)] sm:rounded-2xl sm:pt-0 ${
        isHistoryOpen ? "sm:w-[680px]" : "sm:w-[420px]"
      }`}
      style={{
        background: "linear-gradient(180deg,#154a53 0%,#0b272d 100%)",
        border: "1px solid rgba(174,221,224,0.15)",
        boxShadow: "0 24px 64px -12px rgba(0,0,0,0.5),0 0 0 1px rgba(174,221,224,0.08)",
      }}
    >
      <Header
        isOnline={status?.enabled === true}
        isHistoryOpen={isHistoryOpen}
        isSupportOpen={isSupportOpen}
        onHistory={() => setIsHistoryOpen((v) => !v)}
        onSupport={() => setIsSupportOpen((v) => !v)}
        onNew={startNew}
        onMinimize={onMinimize}
        onClose={onClose}
      />
      <div className="flex min-h-0 flex-1">
        {isHistoryOpen && (
          <aside aria-label={t("Chat history")} className="flex min-h-0 w-full flex-col border-brand-200/10 bg-black/10 sm:w-60 sm:shrink-0 sm:border-r">
            <ChatHistory
              openId={chat.id}
              // Reread after each finished reply, so a new chat appears at once.
              refreshKey={`${chat.id}-${last?.status}-${chat.messages.length}`}
              onOpen={(id) => {
                open(id)
                leaveHistory()
              }}
              onDeleted={(id) => id === chat.id && newChat()}
            />
          </aside>
        )}
        <div className={`min-h-0 min-w-0 flex-1 flex-col ${isHistoryOpen ? "hidden sm:flex" : "flex"}`}>
          {isSupportOpen && <div className="border-b border-brand-200/10 p-3"><SupportCard /></div>}
          <ChatMessages
            chat={chat}
            isOpening={isOpening}
            error={isOff ? "The assistant is switched off. Please contact the front desk." : openError}
            isPatient={isPatient}
            onRetry={retry}
            onLoadOlder={loadOlder}
            onNavigate={onNavigate}
          >
            {chat.messages.length === 0 && !isOpening && !isOff && (
              <Chips
                label={t("Quick questions")}
                questions={(isPatient ? PATIENT_QUESTIONS : STAFF_QUESTIONS).map((question) => t(question))}
                onSelect={send}
              />
            )}
            {followUps.length > 0 && <Chips questions={followUps} onSelect={send} />}
          </ChatMessages>
          {/* Screen readers hear each finished reply once, not every piece of it. */}
          <p className="sr-only" role="log" aria-live="polite">
            {phase === "idle" && last?.role === "assistant" ? last.text : ""}
          </p>
          {status?.disclaimer && <p className="px-4 pb-2 text-center text-[10px] leading-snug text-brand-300">{status.disclaimer}</p>}
          <Composer
            phase={phase}
            isDisabled={isOff || isOpening}
            draft={draft}
            onDraft={onDraft}
            onSend={send}
            onStop={stop}
            inputRef={inputRef}
          />
        </div>
      </div>
    </div>
  )
}
