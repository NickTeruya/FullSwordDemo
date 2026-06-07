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
