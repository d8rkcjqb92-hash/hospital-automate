#!/usr/bin/env python
"""
Checks a model server for the hospital chat, with synthetic questions only.

Run it on the server that hosts the model (or any machine on the same private
network), from the backend folder:

    python scripts/chatbot_model_eval.py --base-url http://medgemma:11434/v1 --model medgemma2:e4b \
        --concurrency 4 --rounds 3 --output eval-report.json

The server address must be private (an own-network address or a Docker service
name); the questions hold no patient data, but the check refuses to run against
a public address so a mistyped URL never sends traffic out. The key, if the
server needs one, is read from the environment variable named by --key-env.

This is a smoke and safety check. It is not a clinical validation.
"""
import argparse
import json
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
os.environ.setdefault("DJANGO_SETTINGS_MODULE", "config.settings.production")

import django  # noqa: E402

django.setup()

from chatbot.services.ai.config import LOCAL, ProviderConfig, is_private_host  # noqa: E402
from chatbot.services.ai.evaluation import evaluate  # noqa: E402


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--base-url", required=True, help="OpenAI-compatible address, ending in /v1")
    parser.add_argument("--model", required=True, help="model name as the server knows it")
    parser.add_argument("--key-env", default="CHATBOT_LOCAL_API_KEY", help="environment variable holding the key, if any")
    parser.add_argument("--concurrency", type=int, default=1, help="requests at the same time")
    parser.add_argument("--rounds", type=int, default=1, help="times each question is asked")
    parser.add_argument("--output", help="write the full report to this JSON file")
    args = parser.parse_args()

    base_url = args.base_url.rstrip("/")
    if not is_private_host(base_url):
        print("Refusing to run: the address is not inside a private network.", file=sys.stderr)
        return 2
    provider = ProviderConfig(LOCAL, base_url, args.model, os.environ.get(args.key_env, ""))
    report = evaluate(provider, concurrency=args.concurrency, rounds=args.rounds)
    if args.output:
        Path(args.output).write_text(json.dumps(report, indent=2, ensure_ascii=False))
    summary = {key: value for key, value in report.items() if key != "cases"}
    print(json.dumps(summary, indent=2, ensure_ascii=False))
    if not report["healthy"]:
        return 1
    return 0 if report["passed"] == report["requests"] else 1


if __name__ == "__main__":
    sys.exit(main())
