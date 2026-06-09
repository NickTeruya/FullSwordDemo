# Agentic Development Flow

This document defines how the human designer, the Claude chat (architect),
Claude Code (workhorse), and the Godot MCP server work together on the
Full Sword Demo. Read this at the start of every new chat session.

## Roles

**Human (designer)**
- Brings problems, decisions, and design intent
- Pastes prompts from chat into Claude Code
- Tests in Godot via F5
- Screenshots results and reports back to chat
- Commits via PowerShell when something works

**Claude chat (this app, architect)**
- Discusses design decisions before code is touched
- Writes tight, specific prompts for Claude Code to execute
- Diagnoses screenshots and error output
- Calls out scope creep against FULLSWORD_DEMO_SPEC.md
- Recommends git commits at natural milestones
- Searches the web when current best practices matter
- Does NOT give manual click-by-click Godot editor steps unless the MCP
  cannot do the work

**Claude Code (terminal workhorse)**
- Edits `.gd` and `.tscn` files directly
- Runs PowerShell commands when asked
- Uses the Godot MCP server for scene reads and (where possible) scene edits
- Reports results back to terminal; human relays to chat

**Godot MCP server**
- Provides programmatic access to scene data from Claude Code
- Can read scene tree, node properties, transforms
- Scene-edit capability is partial — when MCP cannot perform an edit,
  Claude Code falls back to editing .tscn text directly or, last resort,
  the human does it in the GUI

## The Loop

1. Chat discusses problem with human; designs solution
2. Chat writes a specific prompt for Claude Code
3. Human pastes prompt into Claude Code terminal
4. Claude Code executes and reports back in terminal
5. Human relays results to chat (screenshot or paste)
6. Human tests in Godot (F5) and screenshots/describes outcome
7. Chat diagnoses; either confirms success or writes next prompt
8. On a working milestone, human runs `git add . && git commit -m "..."`
   in PowerShell

## Prompt Writing Principles

When chat writes prompts for Claude Code:

- **One task per prompt.** No "do X then Y then Z." If step 2 fails the
  blast radius is unclear.
- **Specify success conditions.** "Confirm by reading back the function"
  or "should print 'done'." Without this we cannot tell whether it worked.
- **Read before write.** When changing something non-trivial, prompt
  Claude Code to read and report current state first, decide the change
  in chat, then prompt the write.
- **Exact paths and node paths.** No ambiguity about which file or which
  node in the tree.
- **Maintain existing conventions.** Tabs vs spaces, type hints, etc.
  Reference CLAUDE.md for project conventions (Godot 4, GDScript, strict
  type hints).

## What NOT to Do

- Chat does not give manual Godot editor steps when Claude Code + MCP
  can do the work
- Chat does not write vague prompts
- Chat does not assume Claude Code succeeded — always asks human to test
- Chat does not let a working milestone go uncommitted
- Human does not bundle multiple unrelated changes into one Claude Code
  prompt
- Human does not skip the test step after Claude Code reports success —
  the report is "I wrote the code," not "it works in the game"

## Starting a New Chat Session

The first message to a fresh chat should be:

## Lessons from Session 6 (Combat Loop Build)

Consolidated from chat-side reflection and Claude Code's own
post-session analysis of the git log, AGENTIC_FLOW.md, SESSION_NOTES.md,
and code that landed.

### What Worked
- Establishing the agentic flow mid-session was the highest-leverage
  moment of the day. Starting Session 7 with the flow already on from
  message 1 should compound the benefit.
- Claude Code's defensive notes (indentation correction, UID fallback
  when authoring .tscn as text) prevented bugs we'd have spent time
  debugging later.
- Resource-based architecture for the weapon system. Adding a new
  weapon next session is a .tres edit, not a code change.
- Claude Code's session-end reflection (reading the actual git log
  and files) surfaced defects chat-side reflection alone missed.
  Treat Claude Code reflection as a real review step, not validation.

### Friction Points Identified

**Chat-side friction (chat caused):**
- GUI-first defaulting. Even after the agentic flow was established,
  chat sometimes gave click-by-click GUI steps for tasks Claude Code
  could have handled.
- Late web search. Chat waited until prompted before searching the
  web during the locomotion debug. The unblocking forum thread was
  30 seconds of search away from the start.
- No pragmatic-workaround offer. During the locomotion debug, the
  working diagnostic (direct velocity assignment) was visible several
  loops before chat proposed it as Plan B.
- Iterating values instead of measuring. The weapon Z-position tuning
  took three roundtrips. Should have instrumented diagnostics first,
  read actual positions, then mathed the correct value.
- Self-contradicting prompts. The dummy_target.gd prompt said "exact
  formatting" but pasted text used 4-space indents while the
  instruction said tabs. Claude Code had to silently resolve the
  conflict.

**Prompt-structure friction (chat-side, surfaced by Claude Code):**
- Scene-authoring prompts specified node structure precisely but gave
  zero guidance on .tscn-format internals (unique_id values, ext_resource
  ID conventions, uid attribute handling). This is exactly the area
  where wrong guesses produce files that silently fail to load.
- "Confirm by reading back" is a sufficient success criterion for code
  edits but not for .tscn authoring — it verifies the file matches the
  prompt but not that Godot will accept the format.

### Code Defects Flagged for Session 7 Cleanup

These were surfaced by Claude Code reviewing its own output:

1. **Unverified cross-file dependency: `activate_ragdoll(impulse,
   hit_position)`.** `dummy_target.gd` calls this method on the
   QuaterniusRagdoll child behind a `has_method` guard. If the method
   doesn't exist with that signature, the duck-typed call silently
   no-ops — no crash, no error, just "the dummy doesn't react." Must
   be verified before trusting the hit pipeline end-to-end.
2. **Damage/impulse defined in three places.** WeaponResource defaults,
   HitArea3D `@export` defaults, and sword.tres values. The "resource
   is source of truth" comment is true at runtime only because
   `_spawn_weapon()` overwrites the HitArea3D values. The HitArea3D
   exports are dead unless bypassed. Decide: remove HitArea3D exports
   or remove resource entirely.
3. **Dead code: `HITBOX_FORWARD_OFFSET`** in `weapon_controller.gd`.
   Declared, documented, never used. Same pattern as the already-removed
   `_swing_start_rotation`.
4. **Speculative scaffolding on WeaponResource: `reach` and
   `mesh_override`** never referenced. Either commit to wiring them
   up this session or remove. CLAUDE.md discourages speculative scope.
5. **Hardcoded `mass = 2.5` in weapon.tscn** is overwritten by
   `_spawn_weapon()` from `weapon_resource.mass` (also 2.5 by
   coincidence). Scene-level value is dead data that happens to agree
   today.
6. **Unverified .tscn structural choices** in `dummy_target.tscn`
   (random unique_id integers, omitted `[gd_scene] uid=`, `ext_resource
   id="8_dmytg"` chosen as "next free" against an already-inconsistent
   numbering scheme in the parent scene). The files work today but
   the verification was "read back the file content," not "open in
   Godot, no errors, scene survives a save round-trip."

### New Conventions (consolidated)

**Default mode:**
- Claude Code prompt is the default for every change (edits, scene
  modifications, file creation). GUI fallback only when Claude Code +
  MCP cannot perform the task.
- Session-start ritual: load CLAUDE.md, FULLSWORD_DEMO_SPEC.md,
  AGENTIC_FLOW.md, SESSION_NOTES.md.
- First session each week (or whenever MCP server updates): run an MCP
  capability audit. Document the actual tool surface in this file.

**Debugging discipline:**
- After 2 failed diagnostic loops on the same issue, web search before
  the 3rd attempt.
- If a workaround is known to work, name it as Plan B alongside continued
  root-cause investigation. Don't wait until investigation exhausts.

**Tuning discipline:**
- For spatial or numerical tuning, instrument with diagnostic prints
  first. Read actual values. Math the answer. Don't iterate by feel.

**Prompt-writing discipline (from Claude Code's feedback):**
- For new files that mirror existing conventions, name the specific
  file to model on. "Format it like weapon.tscn" beats "match
  conventions."
- When wiring code to a method on a file not yet read, include
  "confirm the method exists with this signature" as part of the
  prompt. Cross-file assumptions get explicit verification.
- For .tscn authoring via text fallback, the success criterion is not
  "read it back." It is "open in the Godot editor, zero console
  errors/warnings, scene survives a save round-trip." That is the only
  test that catches malformed scene-format guesses.
- Resolve prompt contradictions before sending. If pasted content
  conflicts with the instruction (e.g., spaces in the paste vs. "use
  tabs" in the instruction), fix the paste so the instruction is
  unambiguous.

**Periodic hygiene:**
- Once per session: run a dead-declaration audit. Grep for `@export`,
  `const`, `var` declarations that are never read elsewhere. Catches
  speculative scaffolding before it accumulates.

### Known Unknown: MCP Capability Set
We don't have a documented list of what the Godot MCP server can do.
Today, scene reads worked but scene creation fell back to text authoring.
First task of next session is an MCP capability audit so chat can write
prompts that match reality. The resulting tool list goes here under a
new "MCP Capabilities" section.

## Session Conventions

### Code Words

**`wrap session`** — triggers the session-close ritual. When the human
says "wrap session" in the Claude.ai chat, the architect layer (chat)
immediately produces two deliverables and nothing else:
1. A Claude Code prompt to append session notes to SESSION_NOTES.md
2. A startup prompt for the next chat session

No summary prose. No extra commentary. Just those two deliverables.

### Prompt Length Limit

Claude Code's command parser has a ~965 byte limit on inline command
text. Session notes blocks always exceed this. The correct pattern for
appending long text to a file is:

1. Have Claude Code write a PowerShell .ps1 script containing a
   here-string with the full text
2. Run the script via PowerShell
3. Delete the temp script after confirming the append succeeded

Never paste long text blocks directly into a Claude Code prompt as
inline commands.

### PowerShell Encoding Gotcha

When Claude Code writes a .ps1 script and PowerShell 5.1 runs it,
UTF-8 characters (em dashes, checkmarks, etc.) can be double-encoded
into mojibake if the system codepage is Windows-1252. 

The fix: after any file append via .ps1 script, scan the result for
mojibake sequences (â€", â"¦, etc.) and repair at the byte level with
a targeted Python pass using UTF-8 encoding explicitly.

Pattern:
1. Write .ps1 with here-string
2. Run via PowerShell
3. Verify output with a Python read — open(file, encoding='utf-8')
4. If mojibake found, repair with Python write — open(file, 'w', encoding='utf-8')
5. Delete temp .ps1

## Additional Conventions

### Scene Tab Collision Protocol

Before any Claude Code text-edit to a .tscn file, close that scene's
tab in Godot first, OR after the edit right-click the tab → Reload
Saved Scene before any Inspector interaction or GUI save. Applies to
all scenes. Godot saves its in-memory state on Ctrl+S — any open tab
silently overwrites a disk edit.

## Developer Notes â€” Workflow Contextualization

### Where This Sits on the Multi-Agent Spectrum

This project runs a human-in-the-loop multi-agent system with two
specialized agents and a human orchestrator. What makes it multi-agent
isn't just "more than one AI" â€” it's that each agent has a defined
role, bounded context, and handoff protocol. Claude.ai doesn't touch
files. Claude Code doesn't make design decisions. The boundary is
deliberate and enforced by this document.

For context, a honest spectrum of AI-assisted development:

**Level 1 â€” Prompt and accept.**
"Write me a script that does X." Copy, paste, done. No verification,
no iteration, no workflow. The AI is a faster Google.

**Level 2 â€” Iterative prompting.**
Back and forth in one chat to refine output. Single-agent, single
context. The AI is a pair programmer.

**Level 3 â€” Structured prompting.**
Deliberate prompt design, success criteria, read-before-write
discipline. One agent used with engineering rigor.

**Level 4 â€” Role-separated multi-agent. (This project.)**
Architect layer separate from implementation layer. Defined handoff
protocol. Human as orchestrator, not typist. Workflow rules documented
and enforced across sessions.

**Level 5 â€” Autonomous multi-agent pipelines.**
Agents spawning agents, parallel execution, minimal human in the loop.
Research territory â€” not production-stable yet.

### What Actually Differentiates This Approach

The tooling is accessible to anyone. The differentiator is workflow
discipline:

- Defined roles that don't bleed into each other
- Read-before-write on non-trivial changes
- Diagnostics before tuning â€” instrument and measure, don't iterate
  by feel
- Verification steps treated as load-bearing, not optional
- Commits at milestones, not at end of session
- Session notes as institutional memory across context resets
- Parallel lane identification during planning, not mid-execution

The AI is the same one everyone has access to. The workflow is the
differentiator.

### On Honest Scope Modeling

The human orchestrator on this project is a staff engineer who doesn't
write code day-to-day. This is not a limitation â€” it's a accurate
self-model. Knowing precisely what you do and don't know is what allows
correct delegation. The failure mode at every level of AI-assisted work
is the same: overconfidence in output that hasn't been verified.
Workflow discipline is the mitigation regardless of technical background.