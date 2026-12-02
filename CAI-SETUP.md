# CAI (Cybersecurity AI) — setup notes

Installed and verified on 2026-12-02. CAI is an autonomous offensive-security
framework. **Only run it against systems you own or are explicitly authorized
to test.**

## What was installed
- Python venv at `.cai-venv/` (Python 3.13)
- `cai-framework 0.5.10` from PyPI
- Pinned `pydantic==2.10.6` to fix a broken import in the archived package
  (the bundled `mcp 1.5.0` uses a pydantic internal removed in newer versions).
- Exact working set frozen to `cai-requirements.lock.txt`.

## To reproduce from scratch
```bash
python3 -m venv .cai-venv
.cai-venv/bin/pip install -r cai-requirements.lock.txt
```

## To run
1. `cp cai.env.example .env` and fill in ONE model + its API key.
2. `.cai-venv/bin/cai`
3. In the REPL: `/agent list`, then `/agent select <name>`, then describe the
   target. `/help` lists all commands.

## Known limitations in THIS environment
- **Recon tools are missing.** CAI drives external tools (nmap, nuclei, ffuf,
  sqlmap, nikto) — none are installed here, only curl/wget. Install what you
  need, or run CAI where they already exist (e.g. a Kali box).
- **This container is ephemeral.** It is reclaimed after inactivity, so the
  venv and keys here will not persist. For real use, install CAI on a machine
  or VPS you control.
- **Network is proxied/restricted.** Outbound traffic goes through an agent
  proxy; reaching arbitrary targets or LLM APIs may be blocked here.

## Safety
- `CAI_PRICE_LIMIT` and `CAI_MAX_TURNS` in `.env` cap cost and runaway loops —
  keep them set.
- CAI is archived upstream (no more updates/fixes). Expect more dependency rot
  over time; the lock file above is your known-good snapshot.
