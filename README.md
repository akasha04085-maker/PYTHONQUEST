# PythonQuest

PythonQuest is a full-stack study app for a small friend group. It runs locally with FastAPI and SQLite. The question editor keeps a LeetCode-style split layout and has an explanation, examples, staged hints, a code editor, and result output.

## Included

- Registration collects a unique user ID, display name, college, department, study year, email, and password. It requires email-link verification, then admin approval. Approval sends a second email.
- First launch shows a one-time form to create the first admin. Admin navigation, approval controls, question tools, and account management are hidden from members; admin APIs enforce the role on the server.
- Password recovery uses one-time links sent to the registered email. Admins can update usernames and display names, search accounts by ID, username, email, college, or department, send reset links, and deactivate or recover member accounts. Account IDs stay stable so challenge history is preserved.
- Admins can author, publish, and bulk-import JSON challenges. Hidden tests stay on the server.
- The bank currently contains 30 original challenges. It supports up to the requested 4,152-question target, but does not fabricate or copy LeetCode's question text. Use original or properly licensed question content when importing. The linked LeetCode-Solutions project contains solution code; it is not a set of reusable question statements, so PythonQuest does not import LeetCode prompts.
- The topic catalog mirrors the labels and reference counts in the supplied screenshot. Those tag counts overlap; PythonQuest's actual local count is displayed separately.
- Current challenges have three step-by-step hints. Admin-created questions require 3–5. Each revealed hint costs 2 points.
- The practice workspace presents one unlocked challenge at a time; after an accepted submission, the next incomplete challenge becomes available. Accepted submissions add points once and update streaks and the shared leaderboard. Levels still unlock in order.
- Run executes in the browser through Pyodide. Submit uses a resource-limited Docker container.
- Optional Gemini tutor runs through the server API key.

## Run locally on Windows

1. Copy `.env.example` to `.env` and configure email before enabling registrations. The app needs SMTP settings to send verification and approval emails.
2. In PowerShell:

```powershell
cd C:\Users\Asus\Documents\Codex\2026-12-26\new-chat-2\outputs\pythonquest
powershell -ExecutionPolicy Bypass -File .\start.ps1
```

The launcher creates a virtual environment and installs requirements on first use, then starts the server and prints its local URL. Open that URL in a browser. First launch asks for the admin account. Use `powershell -ExecutionPolicy Bypass -File .\stop.ps1` to stop the server.

For Docker-graded Submit, install Docker Desktop and pull the runner image once:

```powershell
docker pull python:3.12-alpine
```

## Email verification

Configure these `.env` fields:

```dotenv
APP_PUBLIC_URL=http://127.0.0.1:8001
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USE_SSL=0
SMTP_USER=your-sending-address@gmail.com
SMTP_PASSWORD=your-app-password
SMTP_FROM=your-sending-address@gmail.com
```

For Gmail SMTP, Google requires 2-Step Verification before an App Password can be created, and Google says App Passwords are not recommended when a safer sign-in option is available. For a deployed app, a transactional mail provider is preferable. [Google App Password guidance](https://support.google.com/mail/answer/185833?hl=en)

New members receive a 24-hour verification link. After they click it, the admin can approve them. The approval email then tells them they can sign in. Existing accounts in the current database are preserved and treated as already verified during migration. Password-reset links expire after one hour and work once. Users can request them from the sign-in screen; admins can send one from the Accounts page.

## Share the local app over HTTPS

For a quick development stream, start PythonQuest locally, then use a second PowerShell window:

```powershell
cloudflared tunnel --url http://127.0.0.1:8001
```

Cloudflare prints a temporary `https://….trycloudflare.com` URL. Anyone who has the URL can reach the app unless you add an email restriction. Quick Tunnels are for development; the URL changes when the tunnel stops. [Cloudflare Quick Tunnels](https://developers.cloudflare.com/tunnel/get-started/quick-tunnels/)

For email links and secure cookies to use HTTPS, copy the generated URL into `.env` as `APP_PUBLIC_URL=https://…trycloudflare.com` and set `PYTHONQUEST_SECURE_COOKIE=1`. Restart PythonQuest after changing `.env`; keep both the server and tunnel running. To restrict a Quick Tunnel to invited email addresses, current `cloudflared` releases support `--allowed-mail`. For a stable public address, use a named Cloudflare Tunnel with a domain. [Cloudflare Tunnel setup](https://developers.cloudflare.com/tunnel/get-started/)

## Question authoring and imports

Only admin accounts see the Admin navigation item. The admin form stores title, level, topic tags, difficulty, points, explanation, starter code, visible examples, 3–5 hints, and hidden grader cases. The JSON import expects a top-level object with a `questions` array; each question uses those same fields. It accepts up to the remaining capacity of 4,152. The [example import file](question-import.example.json) shows the schema. The app does not download or mirror protected LeetCode questions.

## Deployment notes

This is designed for local use and a small group, not a hardened public service. Keep the SQLite file on persistent storage and back it up. Before long-term public hosting, add operational monitoring and request throttling, use HTTPS, and consider PostgreSQL with migrations. The code runner disables networking and applies memory, CPU, process, filesystem, output, and time limits. Do not replace it with direct Python execution in the FastAPI process.
