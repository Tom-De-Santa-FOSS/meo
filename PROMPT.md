# One-paste setup prompt

Paste this into your coding agent (Claude Code, opencode or similar), started in the folder where you want Meo. It installs what it safely can and stops for every step that needs you.

```text
Set up the Meo software factory on this machine, following its INSTALL.md exactly.

1. Clone https://github.com/Tom-De-Santa-FOSS/meo.git into ./meo (or pull it if it is there) and read meo/README.md and meo/INSTALL.md.
   Ask me which runtime the seats should use: Claude Code (the default, the tested one) or opencode
   with a model I name (INSTALL.md, Using opencode). For opencode, write MEO_TRANSPORT and MEO_MODEL
   into meo/meo.env.
2. Run ./check.sh from meo/ and show me every MISSING line.
3. Install only what is missing and safe to install without my password: run ./install.sh.
   For anything that needs sudo, a download from a site INSTALL.md does not name, or an account
   (Docker, Python, Band Desktop), tell me the exact step from INSTALL.md and wait for me.
4. Run ./check.sh again and tell me what is left.
5. Then stop and give me, as a numbered list, the steps only I can do, in this order, with the
   exact commands from INSTALL.md:
   - Claude Code: sign in the seats' Claude Code profile (step 4); opencode: install it and sign in
     to my provider with opencode's own login (INSTALL.md, Using opencode),
   - sign in to Band Desktop, then run ./band.sh in my own terminal (step 5),
   - run ./seats.sh in my own terminal and set each seat's permissions in Band Desktop (step 6).
   Wait until I say they are done, then run ./check.sh once more and report.
6. Finally, explain how I send the first kickoff (./run.sh 1, INSTALL.md step 7), how I can tell
   the stage is final, and how to check it (step 8). Do not send it yourself.

Rules:
- Never ask me for a password, token or API key, and never print or paste one.
- Never run band.sh, seats.sh, run.sh, resend.sh or finish.sh yourself: they change my Band
  account or post in a room, and Band accepts that only from me.
- Never post in a Band room, create a room or an agent, or approve a permission on my behalf.
- Read-only commands (check.sh, band daemon status, band list, band whoami, git log) are fine.
- If a step fails, show me the output and the matching row of INSTALL.md's Troubleshooting table.
```
