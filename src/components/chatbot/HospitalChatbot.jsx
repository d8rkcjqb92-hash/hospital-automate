import { useEffect, useState } from "react"
import { useLanguage } from "../../assets/context/LanguageContext.jsx"
import { usePatient } from "../../assets/context/PatientContext.jsx"
import api from "../../services/api.js"
import { selectedHospitalId } from "./chatSession.js"
import ChatWindow from "./ChatWindow.jsx"
import { RobotAvatar } from "./RobotAvatar.jsx"
import { useChat } from "./useChat.js"

// The round launcher on every signed-in page, and the assistant it opens.
// Conversation, draft and a reply in progress live here, above the window,
// so minimizing or closing the window keeps them.
// `audience` is "patient" in the patient portal and "staff" elsewhere; it
// only picks quick questions and card links. The server decides who may ask what.
export default function HospitalChatbot({ audience = "staff" }) {
  const { language, t } = useLanguage()
  // Rendering again when the hospital changes; the saved choice covers pages without the provider.
  const hospitalId = Number(usePatient()?.selectedHospital?.id) || selectedHospitalId()
  const session = useChat({ hospitalId, language })
  // closed | open | minimized
  const [view, setView] = useState("closed")
  const [draft, setDraft] = useState("")
  const [status, setStatus] = useState(null)
  const isOpen = view === "open"
  const { restore } = session

  useEffect(() => {
    if (!isOpen) return undefined
    let isCurrent = true
    // Unknown (an older server, or offline) shows no online mark and no notice.
    api.chatbot.status(language).then(
      (next) => isCurrent && setStatus(next),
      () => isCurrent && setStatus(null),
    )
    return () => {
      isCurrent = false
    }
  }, [isOpen, language])

  const show = () => {
    setView("open")
    restore()
  }

  return (
    <>
      {isOpen && (
        <ChatWindow
          session={session}
          status={status}
          isPatient={audience === "patient"}
          draft={draft}
          onDraft={setDraft}
          onMinimize={() => setView("minimized")}
          onClose={() => setView("closed")}
        />
      )}

      {view === "minimized" && (
        <button
          type="button"
          onClick={show}
          className="fixed right-6 bottom-24 z-50 flex items-center gap-2 rounded-full px-4 py-2 shadow-xl transition-all hover:scale-105 active:scale-95"
          style={{
            background: "linear-gradient(135deg,#258893,#186d79)",
            border: "1px solid rgba(174,221,224,0.2)",
          }}
          aria-label={t("Expand Hospital Automate AI chat")}
        >
          <RobotAvatar size={20} />
          <span className="text-[13px] font-medium text-white">Hospital Automate AI</span>
        </button>
      )}

      <button
        type="button"
        onClick={isOpen ? () => setView("closed") : show}
        // The full-screen window on phones has its own close button.
        className={`fixed right-6 bottom-6 z-50 size-14 items-center justify-center rounded-full transition-all hover:scale-110 active:scale-95 ${
          isOpen ? "hidden sm:flex" : "flex"
        }`}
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
      </button>
    </>
  )
}
