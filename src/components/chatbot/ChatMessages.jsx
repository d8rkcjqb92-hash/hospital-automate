import { useEffect, useRef } from "react"
import { useLanguage } from "../../assets/context/LanguageContext.jsx"
import ChatCards from "./ChatCards.jsx"
import { ReplyAvatar } from "./RobotAvatar.jsx"

const REPLY_BUBBLE = {
  background: "rgba(255,255,255,0.1)",
  border: "1px solid rgba(174,221,224,0.12)",
  borderRadius: "4px 16px 16px 16px",
}
const QUESTION_BUBBLE = { background: "linear-gradient(135deg,#258893,#186d79)", borderRadius: "16px 16px 4px 16px" }
// Within this distance of the end, the list follows a reply being written.
const FOLLOW_DISTANCE_PX = 80

const NOTES = {
  stopped: "You stopped this reply.",
  interrupted: "This reply was cut off before it was finished.",
}

function TypingDots() {
  const { t } = useLanguage()
  return (
    <div className="flex items-center gap-1.5 px-3.5 py-3" style={REPLY_BUBBLE} role="status" aria-label={t("AI is typing")}>
      {[0, 1, 2].map((i) => (
        <span
          key={i}
          className="size-1.5 rounded-full bg-brand-300 opacity-60"
          style={{ animation: `pulse 1.2s ${i * 0.2}s infinite` }}
        />
      ))}
    </div>
  )
}

function Bubble({ message }) {
  const isUser = message.role === "user"
  return (
    <div className="px-3.5 py-2.5" style={isUser ? QUESTION_BUBBLE : REPLY_BUBBLE}>
      <p className="text-[13px] leading-relaxed break-words whitespace-pre-line text-white">{message.text}</p>
    </div>
  )
}

function Message({ message, isLast, isPatient, onRetry, onNavigate }) {
  const { t } = useLanguage()
  if (message.role === "user") {
    return (
      <div className="flex flex-col items-end gap-1 self-end" style={{ maxWidth: "82%" }}>
        <Bubble message={message} />
        <MessageTime time={message.time} />
      </div>
    )
  }
  const isWaiting = message.status === "writing" && !message.text
  const note = NOTES[message.status]
  const canRetry = isLast && message.requestId && (message.status === "interrupted" || message.status === "error")
  return (
    <div className="flex gap-2.5">
      <ReplyAvatar />
      <div className="flex min-w-0 max-w-[85%] flex-col items-start gap-1.5">
        {isWaiting && <TypingDots />}
        {message.text && (
          <Bubble message={{ ...message, text: message.status === "error" ? t(message.text) : message.text }} />
        )}
        {note && <p className="text-[11px] text-brand-300">{t(note)}</p>}
        {canRetry && (
          <button
            type="button"
            onClick={() => onRetry(message)}
            className="rounded-lg bg-white/10 px-3 py-1.5 text-xs font-medium text-white hover:bg-white/20"
          >
            {t("Try again")}
          </button>
        )}
        {isLast && message.status === "complete" && (
          <ChatCards intent={message.intent} isPatient={isPatient} onNavigate={onNavigate} />
        )}
        {!isWaiting && <MessageTime time={message.time} />}
      </div>
    </div>
  )
}

function MessageTime({ time }) {
  return (
    <span className="text-[10px] text-brand-400">
      {time.toLocaleTimeString("en-GB", { hour: "2-digit", minute: "2-digit" })}
    </span>
  )
}

function Welcome() {
  const { t } = useLanguage()
  return (
    <div className="flex gap-2.5">
      <ReplyAvatar />
      <div className="px-3.5 py-2.5" style={REPLY_BUBBLE}>
        <p className="text-[13px] leading-relaxed text-white">👋 {t("Hello! Welcome to Hospital Automate.")}</p>
        <p className="mt-1 text-[13px] leading-relaxed text-brand-200">{t("How can I help you today?")}</p>
      </div>
    </div>
  )
}

export default function ChatMessages({ chat, isOpening, error, isPatient, onRetry, onLoadOlder, onNavigate, children }) {
  const { t } = useLanguage()
  const listRef = useRef(null)
  const isFollowingRef = useRef(true)
  const { messages } = chat
  const last = messages.at(-1)

  // A new question always scrolls into view; a growing reply only while the
  // reader is at the end, so reading back is not interrupted.
  const lastQuestion = messages.findLast((m) => m.role === "user")?.id
  useEffect(() => {
    isFollowingRef.current = true
  }, [lastQuestion, chat.id])
  // Anything that makes the list taller counts: text, and cards that load later.
  useEffect(() => {
    const list = listRef.current
    const follow = () => {
      if (isFollowingRef.current) list.scrollTop = list.scrollHeight
    }
    follow()
    if (typeof ResizeObserver === "undefined") return undefined
    const observer = new ResizeObserver(follow)
    observer.observe(list)
    observer.observe(list.firstElementChild)
    return () => observer.disconnect()
  }, [chat.id])

  const onScroll = ({ currentTarget: list }) => {
    isFollowingRef.current = list.scrollHeight - list.scrollTop - list.clientHeight < FOLLOW_DISTANCE_PX
  }

  return (
    <div
      ref={listRef}
      onScroll={onScroll}
      className="min-h-0 flex-1 overflow-y-auto overscroll-contain [scrollbar-color:rgba(174,221,224,0.2)_transparent] [scrollbar-width:thin]"
    >
      <div className="flex flex-col gap-3 px-4 py-4">
        {chat.hasMore ? (
          <button type="button" onClick={onLoadOlder} className="self-center rounded-full bg-white/10 px-3 py-1 text-xs text-brand-200 hover:text-white">
            {t("Show earlier messages")}
          </button>
        ) : (
          <Welcome />
        )}
        {isOpening && <p role="status" className="text-center text-xs text-brand-300">{t("Opening the conversation…")}</p>}
        {error && <p role="alert" className="rounded-lg bg-white/10 px-3 py-2 text-xs text-white">{t(error)}</p>}
        {messages.map((message) => (
          <Message
            key={message.id}
            message={message}
            isLast={message === last}
            isPatient={isPatient}
            onRetry={onRetry}
            onNavigate={onNavigate}
          />
        ))}
        {children}
      </div>
    </div>
  )
}
