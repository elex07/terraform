#!/usr/bin/env python3
import argparse
import re
import subprocess
import sys
from pathlib import Path
from google import genai
from google.genai import types

SYSTEM_INSTRUCTION = """You are a senior infrastructure engineer writing Terraform (HCL).
Rules:
- Output ONLY valid Terraform HCL code.
- Do not include markdown fences (```) or explanatory prose.
- Pin provider versions and include sensible variables or outputs where helpful.
- Follow standard Terraform formatting and naming conventions.
"""

def strip_fences(text: str) -> str:
    cleaned = text.strip()
    cleaned = re.sub(r"^```(?:hcl|terraform)?\s*\n", "", cleaned)
    cleaned = re.sub(r"\n```\s*$", "", cleaned)
    return cleaned.strip() + "\n"

def main() -> int:
    parser = argparse.ArgumentParser(description="Generate Terraform HCL from a prompt.")
    parser.add_argument("prompt", nargs="?", help="Infrastructure description (or pass via stdin)")
    parser.add_argument("-o", "--out", default="main.tf", help="Output .tf file path")
    parser.add_argument("-m", "--model", default="gemini-3.5-flash-lite", help="Gemini model name")
    parser.add_argument("--validate", action="store_true", help="Run terraform fmt and validate")
    args = parser.parse_args()

    prompt = args.prompt if args.prompt else sys.stdin.read().strip()
    if not prompt:
        print("Error: provide a prompt argument or pipe text via stdin.", file=sys.stderr)
        return 1

    client = genai.Client()
    response = client.models.generate_content(
        model=args.model,
        contents=prompt,
        config=types.GenerateContentConfig(
            system_instruction=SYSTEM_INSTRUCTION,
            temperature=0.2,
        ),
    )

    if not response.text:
        print("Error: empty response from model.", file=sys.stderr)
        return 1

    out_path = Path(args.out)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(strip_fences(response.text), encoding="utf-8")
    print(f"Wrote {out_path}")

    if args.validate:
        subprocess.run(["terraform", "fmt", str(out_path)], check=False)
        subprocess.run(["terraform", "validate"], cwd=out_path.parent, check=False)

    return 0

if __name__ == "__main__":
    raise SystemExit(main())
