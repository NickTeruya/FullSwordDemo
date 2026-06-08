# Full Sword Demo — Startup & Recovery

How to start a session, and how to fix things when the setup breaks.

## Quick Start (every session)

```powershell
fullsword
```

That's it, after one-time setup below. The function cd's to the project,
copies a chat bootstrap message to your clipboard, and tells you what to
do next.

If `fullsword` isn't defined yet, see **First-time setup** below.

## What "starting a session" actually involves

There are three things running in parallel during a working session:

1. **Godot editor** — open the project. Verify script auto-reload is OFF
   (Editor Settings → Text Editor → Files → Auto Reload Scripts on
   External Change). Auto-reload races with Claude Code edits and
   produces silent bugs.
2. **Claude Code** in Windows Terminal — `claude` from the project root.
   Verify the Godot MCP server is connected with `/mcp`.
3. **Claude.ai chat** in browser — paste the bootstrap message
   (clipboard from `fullsword`), fill in the session status line first.

The first session of any work block, do all three. Mid-flow restarts of
any one of these is also documented below.

## First-time setup (do once)

### 1. Add the `fullsword` function to your PowerShell profile

In Windows Terminal, run:

```powershell
notepad $PROFILE
```

If it says the file doesn't exist, accept the prompt to create it. Add:

```powershell
function fullsword {
    & "C:\Users\nickw\Documents\FullSwordDemo\start-session.ps1"
    Set-Location "C:\Users\nickw\Documents\FullSwordDemo"
}
```

Save, close, and in a new terminal tab try `fullsword`. You should see
the session banner and "copied to clipboard."

### 2. Verify MCP server registration

In a Claude Code session, `/mcp` should list the Godot MCP server as
connected. If it's missing or shows env-var errors, see **Recovery: MCP
server is broken** below.

## Pre-session checklist

Before any agent work in a fresh session, verify:

- [ ] Godot is open with the project loaded
- [ ] Editor Settings → Script auto-reload is OFF
- [ ] Claude Code is running with `/mcp` showing the Godot server connected
- [ ] Claude.ai chat has loaded the four project files
  (CLAUDE.md, FULLSWORD_DEMO_SPEC.md, AGENTIC_FLOW.md, SESSION_NOTES.md)
- [ ] Bootstrap pasted with the status line filled in

The fifth one is the only thing that requires actual thinking — the rest
are mechanical and the script/checklist exists so you don't skip them.

## Recovery

### MCP server is broken (missing or env vars lost)

Symptoms: `/mcp` in Claude Code shows no Godot server, or shows it but
calls fail with "GODOT_PATH not set" / "GODOT_PROJECT_PATH not set."

Fix: remove the server and re-add it with explicit env flags. From the
project root in Windows Terminal:

```powershell
# Remove the broken registration
claude mcp remove godot

# Re-add with full env vars at local scope
claude mcp add godot `
    -s local `
    -e GODOT_PATH="C:\Path\To\godot.exe" `
    -e GODOT_PROJECT_PATH="C:\Users\nickw\Documents\FullSwordDemo" `
    -- node "C:\Path\To\godot-mcp\build\index.js"
```

Replace the two `Path\To` values with your actual install paths. Then
restart Claude Code and verify with `/mcp`.

### Claude Code auto-update failed ("claude.exe in use")

Symptoms: orange banner saying "Auto-update failed: claude.exe in use
(close other Claude Code sessions, including VS Code)."

This does NOT block the current session. It's a background update
warning. Continue working. To clear it:

1. Note what session you're in (so you can resume after restart)
2. Exit Claude Code (Ctrl+C or `/exit`)
3. Close any VS Code window that has the Claude extension running
4. Run `fullsword` again — the update will apply on launch

### Need to restart Claude Code mid-session

Claude Code has no conversation memory across restarts. Re-establish
context manually:

1. Before exiting: ask Claude Code to summarize what it just did. Keep
   the terminal scrollback or copy it into chat.
2. Exit (`/exit`), restart (`fullsword`, then `claude`).
3. First prompt: "We're mid-Session N. Just finished X. Next task is Y.
   Read CLAUDE.md and AGENTIC_FLOW.md first."

The Claude.ai chat side does NOT need to restart — it keeps the
conversation. Only Claude Code's terminal state is lost.

### Need to restart Claude.ai chat mid-session

Open a new chat in the same project. The project files reload
automatically. Paste a fresh bootstrap with status reflecting where you
actually are.

### File encoding corruption (PowerShell wrote UTF-16 BOM)

Symptoms: Godot can't load a file Claude Code or PowerShell just wrote;
the file looks fine in a text editor but has weird leading bytes.

PowerShell's default `>` redirect and some cmdlets write UTF-16 with
BOM. Always use:

```powershell
Set-Content -Path "file.gd" -Value $content -Encoding UTF8
```

To fix an already-corrupted file: read it, save it back with explicit
`-Encoding UTF8`. Or use Claude Code to rewrite it — `claude code`
writes plain UTF-8 by default.

### Godot won't load a scene Claude Code just authored as text

Symptoms: Open the .tscn in Godot, get console errors about missing
resources, malformed sections, or invalid UIDs.

The Session 6 reflection in AGENTIC_FLOW.md flagged this: "read it back"
is not a sufficient verification for .tscn authoring. The only real test
is open-in-editor → no errors → save round-trip → still no errors.

Fastest fix when this happens:
1. Note exactly what error Godot reports
2. Paste it back into chat — let architect-layer decide whether to fix
   the file in place or have Claude Code rewrite it
3. If the file is small, hand-fixing in Godot is often faster than
   another round trip

## Useful commands reference

In Claude Code:
- `/mcp` — list connected MCP servers
- `/status` — token usage, session state
- `/exit` — close cleanly
- `/btw` — ask a side question without interrupting current work

Git, from project root:
> ⚠️ PowerShell does not support && as a command separator. Run git commands one at a time, or use semicolons: `git add -A; git commit -m "..."`
- `git status` — what's changed
- `git log --oneline -10` — recent milestones
- `git tag` — list milestone tags
- `q` — exit git pager when it gets stuck

Godot editor:
- F5 — run scene
- F6 — run current scene
- F1 — class documentation for selected node/type

## When in doubt

If something is broken in a way not covered here, the diagnostic
hierarchy from AGENTIC_FLOW.md applies:

1. Two failed attempts at the same thing → web search before the third
2. Diagnostic prints before tuning, always
3. If still stuck, name the constraint clearly in chat before
   proposing workarounds

Then update this file with the new failure mode and the fix. The doc
gets better with use; that's the point.
