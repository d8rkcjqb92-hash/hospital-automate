import { useCallback, useEffect, useState } from "react"
import { Check, Pencil, Search, Trash2, X } from "lucide-react"
import { useLanguage } from "../../assets/context/LanguageContext.jsx"
import api from "../../services/api.js"
import { chatErrorMessage } from "./chatSession.js"

const SEARCH_DELAY_MS = 300
const TITLE_MAX_LENGTH = 120
const ICON_BUTTON = "rounded-md p-1.5 text-brand-300 hover:bg-white/10 hover:text-white"

function Row({ item, isOpen, onOpen, onRenamed, onDeleted }) {
  const { language, t } = useLanguage()
  // "" | "rename" | "delete"
  const [mode, setMode] = useState("")
  const [title, setTitle] = useState(item.title)
  const [error, setError] = useState("")
  const name = item.title || t("New chat")

  const run = async (action) => {
    setError("")
    try {
      await action()
      setMode("")
    } catch (failure) {
      setError(chatErrorMessage(failure))
    }
  }
  const rename = () => run(async () => {
    const wanted = title.trim()
    if (wanted && wanted !== item.title) onRenamed(await api.chatbot.renameConversation(item.id, wanted))
  })
  const remove = () => run(async () => {
    await api.chatbot.deleteConversation(item.id)
    onDeleted(item.id)
  })

  return (
    <li className={`rounded-lg ${isOpen ? "bg-white/15" : "hover:bg-white/5"}`}>
      {mode === "rename" ? (
        <form className="flex items-center gap-1 p-1.5" onSubmit={(e) => { e.preventDefault(); rename() }}>
          <input
            autoFocus
            value={title}
            maxLength={TITLE_MAX_LENGTH}
            onChange={(e) => setTitle(e.target.value)}
            onKeyDown={(e) => {
              if (e.key !== "Escape") return
              e.stopPropagation()
              setMode("")
            }}
            aria-label={t("Chat name")}
            className="min-w-0 flex-1 rounded-md bg-white/10 px-2 py-1 text-xs text-white outline-none ring-1 ring-brand-500"
          />
          <button type="submit" className={ICON_BUTTON} aria-label={t("Save name")}><Check size={14} aria-hidden="true" /></button>
          <button type="button" className={ICON_BUTTON} onClick={() => setMode("")} aria-label={t("Cancel")}><X size={14} aria-hidden="true" /></button>
        </form>
      ) : (
        <div className="flex items-center">
          <button type="button" onClick={() => onOpen(item.id)} aria-current={isOpen || undefined} className="min-w-0 flex-1 px-2.5 py-2 text-left">
            <span className="block truncate text-xs font-medium text-white">{name}</span>
            <span className="block truncate text-[11px] text-brand-300">
              {new Date(item.updated_at).toLocaleDateString(language === "hi" ? "hi-IN" : "en-GB", { day: "2-digit", month: "short" })}
              {item.last_message && ` · ${item.last_message}`}
            </span>
          </button>
          <button type="button" className={ICON_BUTTON} onClick={() => { setTitle(item.title); setMode("rename") }} aria-label={t("Rename {name}", { name })}>
            <Pencil size={13} aria-hidden="true" />
          </button>
          <button type="button" className={ICON_BUTTON} onClick={() => setMode("delete")} aria-label={t("Delete {name}", { name })}>
            <Trash2 size={13} aria-hidden="true" />
          </button>
        </div>
      )}
      {mode === "delete" && (
        <div className="flex items-center gap-2 px-2.5 pb-2 text-[11px] text-brand-100">
          <span className="flex-1">{t("Delete this chat?")}</span>
          <button type="button" onClick={remove} className="rounded-md bg-red-600 px-2 py-1 font-medium text-white hover:bg-red-500">{t("Delete")}</button>
          <button type="button" onClick={() => setMode("")} className="rounded-md bg-white/10 px-2 py-1 font-medium text-white hover:bg-white/20">{t("Keep")}</button>
        </div>
      )}
      {error && <p role="alert" className="px-2.5 pb-2 text-[11px] text-red-200">{t(error)}</p>}
    </li>
  )
}

/** The person's own conversations at this hospital, newest first. */
export default function ChatHistory({ openId, refreshKey, onOpen, onDeleted }) {
  const { t } = useLanguage()
  const [search, setSearch] = useState("")
  const [state, setState] = useState({ items: null, page: 1, hasMore: false, error: "" })

  const load = useCallback(async (words, page) => {
    const data = await api.chatbot.conversations({ search: words, page })
    return { items: data.conversations || [], page, hasMore: Boolean(data.has_more), error: "" }
  }, [])

  useEffect(() => {
    let isCurrent = true
    const timer = setTimeout(() => {
      load(search.trim(), 1).then(
        (next) => isCurrent && setState(next),
        (error) => isCurrent && setState((s) => ({ ...s, items: s.items || [], error: chatErrorMessage(error) })),
      )
    }, search ? SEARCH_DELAY_MS : 0)
    return () => {
      isCurrent = false
      clearTimeout(timer)
    }
  }, [load, search, refreshKey])

  const loadMore = async () => {
    try {
      const next = await load(search.trim(), state.page + 1)
      setState((s) => ({ ...next, items: [...s.items, ...next.items] }))
    } catch (error) {
      setState((s) => ({ ...s, error: chatErrorMessage(error) }))
    }
  }

  const { items, hasMore, error } = state
  return (
    <div className="flex min-h-0 flex-1 flex-col">
      <label className="m-3 flex items-center gap-2 rounded-full bg-white/10 px-3 py-1.5 ring-1 ring-brand-700/60 focus-within:ring-brand-500">
        <Search size={13} className="text-brand-300" aria-hidden="true" />
        <input
          type="search"
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          placeholder={t("Search chats")}
          aria-label={t("Search chats")}
          className="min-w-0 flex-1 bg-transparent text-xs text-white placeholder-brand-400 outline-none"
        />
      </label>
      {error && <p role="alert" className="mx-3 mb-2 text-xs text-white">{t(error)}</p>}
      {!items && <p role="status" className="px-4 text-xs text-brand-300">{t("Loading")}…</p>}
      {items?.length === 0 && !error && (
        <p className="px-4 text-xs text-brand-300">{t(search ? "No chats match your search." : "Your chats will appear here.")}</p>
      )}
      <ul className="min-h-0 flex-1 space-y-0.5 overflow-y-auto px-2 pb-3 [scrollbar-color:rgba(174,221,224,0.2)_transparent] [scrollbar-width:thin]">
        {items?.map((item) => (
          <Row
            key={item.id}
            item={item}
            isOpen={item.id === openId}
            onOpen={onOpen}
            onRenamed={(renamed) => setState((s) => ({ ...s, items: s.items.map((i) => (i.id === renamed.id ? renamed : i)) }))}
            onDeleted={(id) => {
              setState((s) => ({ ...s, items: s.items.filter((i) => i.id !== id) }))
              onDeleted(id)
            }}
          />
        ))}
        {hasMore && (
          <li>
            <button type="button" onClick={loadMore} className="w-full rounded-lg px-2 py-2 text-xs text-brand-200 hover:bg-white/5 hover:text-white">
              {t("Show more")}
            </button>
          </li>
        )}
      </ul>
    </div>
  )
}
