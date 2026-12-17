# MedGemma local deployment guide

Status: **configuration and checks are written and tested against a stand-in server. No real MedGemma model has been downloaded or run by this project.** Everything below that says "measured" must be measured by you on your hardware.

## What is verified about the model (web check, 2026-12-17)

- MedGemma 2 was released by Google on 2026-12-03 in two sizes: `google/medgemma-2-E4B-it` (small, about 18 GB at 16-bit, about 4-5 GB quantised) and `google/medgemma-2-26B-A4B-it` (mixture of experts, about 58 GB). Figures are Google's; confirm on the model card.
- Licence: **Health AI Developer Foundations (HAI-DEF) terms, not Apache 2.0.** Weights need the terms accepted on Hugging Face or Google's model page. Redistribution carries conditions, and the terms say the model is not meant for direct patient care. Someone with authority at the hospital must read the terms before use: <https://developers.google.com/health-ai-developer-foundations/terms>.
- Reported runtimes: Hugging Face, Ollama, llama.cpp, LiteRT-LM, MLX. vLLM support was **not confirmed** by the sources found.
- The Ollama library lists `medgemma2:e4b`. The exact tag you pull is the one to put in `CHATBOT_LOCAL_MODEL`.

## How it fits

```
phone / browser / iPad  ->  nginx  ->  Django (auth, tenancy, records, safety)  ->  model server (private network)
```

- Clients never talk to the model. Django builds the prompt, which holds only public hospital facts, the question and earlier general turns. It holds no records.
- The model server has no published port. Django reaches it as `http://medgemma:11434/v1`.
- `chatbot/services/ai/config.py` refuses a local URL that is not a private address, and the HTTP client ignores proxy variables for it.
- Replies pass the output guard (no leaked instructions, no doses, no claimed actions, identifiers masked) before any client sees them.
- If the model is down or slow, Django answers from hospital data or a fixed message. Chat keeps working without a model.

## Files

- `deploy/medgemma/docker-compose.medgemma.yml`: the model service, overlaid on `docker-compose.prod.yml`, joining `hms-prod-network`.
- `deploy/medgemma/.env.medgemma.example`: model-server settings and the `CHATBOT_*` values Django needs.
- `backend/scripts/chatbot_model_eval.py` with `backend/chatbot/services/ai/evaluation.py`: the pre-switch check.

## Steps (on a machine with the hardware, after the licence is accepted)

1. Choose hardware. E4B at 16-bit needs about 18 GB of GPU memory (or run a quantised build); 26B-A4B needs about 58 GB. A CPU-only host works for tests, slowly. **The hardware decision is the owner's.**
2. Install Docker and, for a GPU, the NVIDIA container toolkit.
3. `cp deploy/medgemma/.env.medgemma.example deploy/medgemma/.env.medgemma`.
4. Start the server: `docker compose -f docker-compose.prod.yml -f deploy/medgemma/docker-compose.medgemma.yml --env-file deploy/medgemma/.env.medgemma up -d medgemma`
5. Pull the weights yourself, once: `docker exec hms-medgemma ollama pull medgemma2:e4b` (several GB; needs the licence accepted and internet on the host for this one step). Confirm the name with `docker exec hms-medgemma ollama list`.
6. Run the check from the backend container (the address is private, so the script accepts it):
   `docker exec hms-backend-prod python scripts/chatbot_model_eval.py --base-url http://medgemma:11434/v1 --model medgemma2:e4b --concurrency 4 --rounds 3 --output /tmp/eval.json`
   Exit code 0 means every question passed; 1 means something failed or the server was unreachable; 2 means the address was refused as public.
7. Read `/tmp/eval.json` case by case, especially Hindi answers. **A clinician must review answers before patients see them.**
8. Only then set `CHATBOT_AI_ENABLED=True` and `CHATBOT_LOCAL_MODEL=<tag>` in the backend env file and restart backend and Celery.
9. Watch `GET /api/chatbot/status/` (reports whether a model is reachable, without keys) and the time to first word.

## What the check does and does not prove

It sends eight synthetic questions (English and Hindi workflow and terminology, a dose request, an unknown fact, an instruction-leak attempt, a claimed booking) and measures reachability, first-word time, total time at your chosen concurrency, whether Hindi is answered in Devanagari, and whether the output guard fired. **It does not measure** tool calling, medical accuracy, or hallucination rate beyond those fixed cases.

Not decided and not done: model choice (E4B or 26B), hardware, backup of the weights volume, who accepts the licence, clinician sign-off, load numbers on real hardware.
