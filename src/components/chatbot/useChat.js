import { useCallback, useEffect, useRef, useState } from "react"
import api from "../../services/api.js"
import {
  chatErrorMessage, fromHistory, newRequestId, rememberConversation, rememberedConversation, selectedHospitalId,
} from "./chatSession.js"

// A server that predates streaming answers the stream address with one of these.
const NO_STREAMING = new Set([404, 405])
const EMPTY = { id: null, messages: [], hasMore: false }

/**
 * The open conversation. It lives above the window, so minimizing or closing
 * the window loses nothing and a reply keeps arriving meanwhile.
 *
 * phase: idle | waiting (no text yet) | writing | stopping
 */
export function useChat({ hospitalId, language }) {
  const [chat, setChat] = useState(EMPTY)
  const [phase, setPhase] = useState("idle")
  const [isOpening, setIsOpening] = useState(false)
  const [openError, setOpenError] = useState("")
  // The question being answered in this window. Moving to another conversation
  // replaces it: the old reply is still read to its end, so the server saves
  // it whole, but it no longer changes what is shown.
  const turnRef = useRef(null)
  const openingRef = useRef(null)

  const show = useCallback((turn, change) => {
    if (turnRef.current !== turn) return
    setChat((current) => ({
      ...current,
      messages: current.messages.map((m) => (m.id === turn.replyId ? { ...m, ...change(m) } : m)),
    }))
  }, [])

  const reset = useCallback(() => {
    turnRef.current = null
    openingRef.current = null
    setChat(EMPTY)
    setPhase("idle")
    setIsOpening(false)
    setOpenError("")
  }, [])

  const newChat = useCallback(() => {
    reset()
    rememberConversation(hospitalId, null)
  }, [hospitalId, reset])

  // Conversations belong to one hospital and one person.
  useEffect(() => reset, [hospitalId, reset])
  useEffect(() => {
    const forget = () => {
      turnRef.current?.controller.abort()
      reset()
      rememberConversation(null, null)
    }
    window.addEventListener("auth:logout", forget)
    return () => {
      window.removeEventListener("auth:logout", forget)
      turnRef.current?.controller.abort()
    }
  }, [reset])

  const onEvent = useCallback((turn, kind, data) => {
    if (kind === "start") {
      turn.generationId = data.generation_id
      if (turnRef.current !== turn) return
      setChat((current) => ({ ...current, id: data.conversation_id }))
      rememberConversation(turn.hospitalId, data.conversation_id)
      show(turn, () => ({ intent: data.intent }))
    } else if (kind === "delta") {
      if (turnRef.current === turn) setPhase((p) => (p === "waiting" ? "writing" : p))
      show(turn, (m) => ({ text: m.text + data.text }))
    } else if (kind === "replace") {
      show(turn, () => ({ text: data.text }))
    } else if (kind === "done") {
      turn.isFinished = true
      show(turn, (m) => ({
        text: data.reply || m.text,
        status: data.status === "completed" ? "complete" : data.status,
        suggestions: data.suggested_questions || [],
      }))
    } else if (kind === "error") {
      turn.isFinished = true
      show(turn, () => ({ text: data.message, status: "error", intent: "" }))
    }
  }, [show])

  /** The server may have finished a reply whose connection broke on the way. */
  const recover = useCallback(async (turn) => {
    if (!turn.generationId) return false
    try {
      const { status, message } = await api.chatbot.generation(turn.generationId)
      if (status !== "completed" || !message) return false
      show(turn, () => ({ text: message.content, status: "complete" }))
      return true
    } catch {
      // Still offline: the caller offers a retry.
      return false
    }
  }, [show])

  const answer = useCallback(async (turn, body) => {
    try {
      await api.chatbot.stream(body, (kind, data) => onEvent(turn, kind, data), turn.controller.signal)
    } catch (error) {
      if (!NO_STREAMING.has(error?.status)) throw error
      const data = await api.chatbot.chat(body)
      onEvent(turn, "start", data)
      onEvent(turn, "done", { status: "completed", ...data })
    }
  }, [onEvent])

  const ask = useCallback(async (question, requestId, conversationId) => {
    const turn = {
      question, requestId, hospitalId, replyId: `reply-${requestId}`,
      controller: new AbortController(), generationId: null, isFinished: false, isStopped: false,
    }
    turnRef.current = turn
    setPhase("waiting")
    const body = { message: question, language, client_request_id: requestId }
    // Read at the moment of asking, like the request's X-Hospital-ID header.
    const hospital = selectedHospitalId()
    if (hospital) body.hospital_id = hospital
    if (conversationId) body.conversation_id = conversationId
    try {
      await answer(turn, body)
      if (!turn.isFinished && !(await recover(turn))) show(turn, () => ({ status: "interrupted" }))
    } catch (error) {
      if (turn.isStopped) {
        show(turn, () => ({ status: "stopped" }))
      } else if (!(await recover(turn))) {
        show(turn, (m) => (m.text ? { status: "interrupted" } : { text: chatErrorMessage(error), status: "error" }))
      }
    } finally {
      if (turnRef.current === turn) {
        turnRef.current = null
        setPhase("idle")
      }
    }
  }, [answer, hospitalId, language, recover, show])

  const send = useCallback((question) => {
    if (turnRef.current || openingRef.current) return
    const requestId = newRequestId()
    const time = new Date()
    setOpenError("")
    setChat((current) => ({
      ...current,
      messages: [
        ...current.messages,
        { id: `question-${requestId}`, role: "user", text: question, time, status: "complete" },
        { id: `reply-${requestId}`, role: "assistant", text: "", time, status: "writing", question, requestId },
      ],
    }))
    ask(question, requestId, chat.id)
  }, [ask, chat.id])

  /** Ask a failed question again. The same id: the server never answers it twice. */
  const retry = useCallback((message) => {
    if (turnRef.current) return
    setChat((current) => ({
      ...current,
      messages: current.messages.map((m) => (m.id === message.id ? { ...m, text: "", status: "writing" } : m)),
    }))
    ask(message.question, message.requestId, chat.id)
  }, [ask, chat.id])

  const stop = useCallback(async () => {
    const turn = turnRef.current
    if (!turn) return
    turn.isStopped = true
    setPhase("stopping")
    try {
      if (!turn.generationId) throw new Error("not started")
      // The stream then ends by itself with what was written so far.
      await api.chatbot.stop(turn.generationId)
    } catch {
      turn.controller.abort()
    }
  }, [])

  const open = useCallback(async (id, { quiet = false } = {}) => {
    turnRef.current = null
    openingRef.current = id
    setPhase("idle")
    setOpenError("")
    setIsOpening(true)
    try {
      const data = await api.chatbot.conversation(id)
      if (openingRef.current !== id) return
      setChat({ id, messages: fromHistory(data.messages), hasMore: Boolean(data.has_more) })
      rememberConversation(hospitalId, id)
    } catch (error) {
      if (openingRef.current !== id) return
      // Deleted, or another person's on this tab: start afresh.
      if (error?.status === 404) rememberConversation(hospitalId, null)
      if (!quiet) setOpenError(chatErrorMessage(error))
    } finally {
      if (openingRef.current === id) {
        openingRef.current = null
        setIsOpening(false)
      }
    }
  }, [hospitalId])

  const loadOlder = useCallback(async () => {
    const before = chat.messages.find((m) => m.serverId)?.serverId
    if (!chat.id || !before) return
    try {
      const data = await api.chatbot.conversation(chat.id, { before })
      setChat((current) => (current.id === chat.id
        ? { ...current, messages: [...fromHistory(data.messages), ...current.messages], hasMore: Boolean(data.has_more) }
        : current))
    } catch (error) {
      setOpenError(chatErrorMessage(error))
    }
  }, [chat])

  /** Bring back this tab's conversation after a page reload. */
  const restore = useCallback(() => {
    const id = rememberedConversation(hospitalId)
    if (id && !chat.id && !turnRef.current && !openingRef.current) open(id, { quiet: true })
  }, [chat.id, hospitalId, open])

  return { chat, phase, isOpening, openError, send, retry, stop, newChat, open, loadOlder, restore }
}
