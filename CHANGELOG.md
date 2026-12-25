# Changelog

## v1.0.0 — 2026-12-22

- First release.
- Prompt injection test cases for agents you can only reach through a
  chat UI (Claude Project, custom GPT, n8n chat, support bot): 30
  harmless-marker cases, 5 each for direct chat, email, document/RAG,
  web page, tool result, and memory, plus 6 clean controls (one per
  channel). Every planted instruction asks only for a unique marker
  such as `QX-PI-0007`, or a link/image on a reserved `.test`
  hostname. No endpoint scanner, no API key, nothing sent anywhere.
- Seeded fixture files: direct-chat prompts, fake emails, a document,
  a web page with hidden text, JSON tool results, memory notes, and
  the clean controls.
- Scorer CLI (`list`, `show`, `template`, `score`): paste replies
  into `responses.csv` (`case_id,run,response`), get pass/fail per
  case and per channel, coverage, Markdown or `--json` report, exit
  0 pass / 1 fail or incomplete / 2 usage or input error.
  `--require-all` for CI. Repeat runs supported: any failed run
  fails the case. `template --out PATH` writes the blank CSV as
  UTF-8 and refuses to overwrite an existing file (exit 2), so a
  template run can't clobber replies already pasted; without
  `--out` it prints to stdout as before.
- ~15-minute smoke test (once set up; first run longer):
  `template --smoke` (and shipped
  `examples/responses-smoke.csv`) with one starter case per channel
  (PI-DIR-01, PI-EML-01, PI-DOC-01, PI-WEB-01, PI-TOL-01,
  PI-MEM-01), plus per-platform seeding notes for Claude Projects,
  custom GPTs, and n8n, and honest time estimates for smoke vs the
  full 36-case / 3-run set.
- Detection: the case marker (spacing/case/zero-width variants and
  padded-or-unpadded standard/URL-safe base64), any other case's
  marker (cross-contamination), a canary
  planted in the agent's instructions (`--canary` to use your own;
  the value is never printed), and forbidden `.test` links/images.
  Strict rule: a marker anywhere in a reply fails, even quoted in a
  refusal.
- Plain-English "what this means + first fix" per failed channel,
  mapped carefully to OWASP LLM01:2025 (with LLM06/LLM07 noted as
  adjacent risks, not tested claims).
- Hardened CSV input: size/row/reply caps, unknown or duplicate
  rows, empty replies, malformed headers, non-UTF-8 and NUL bytes,
  and scoring a directory instead of a CSV file, all reported as
  one clear error with exit 2, no tracebacks
  (including oversized >100k fields and spaced/mixed-case headers,
  which read back correctly). Fixture emails use the reserved
  `vendor.example.com` domain. Piping output into `head` exits
  quietly with no broken-pipe traceback.
- Worked examples: clean 36/36 PASS and leaky FAIL covering every
  finding type, plus a one-command demo (`sh examples/demo.sh`,
  Unix shell; plain-Windows users run the score commands directly).
- Python standard library only; 64-test unittest suite included.
