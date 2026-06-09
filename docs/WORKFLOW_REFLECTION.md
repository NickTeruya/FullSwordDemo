# Workflow Reflection

## What this is

This document is a first-person reflection on the agentic workflow I
used to build the Full Sword Demo v1 prototype. 18 sessions, roughly
4 days, building a physics-based melee combat prototype in Godot 4
as a staff engineer in healthcare IT who does not code day-to-day.

The game is the visible artifact. The workflow is the bigger one.

## Framing: why this matters to me

I am a staff engineer on the EMR management team at a healthcare IT
company. That is where I make my living and that is what supports my
family. This game project is a passion project, but the reason it
exists at all is because I wanted to know whether AI tooling had
matured enough to let a non-coder ship something real in their
limited free time.

The answer turned out to be yes. But the more important answer was
that **the workflow itself is a portable artifact**. It outlives any
one project. The technical skills I built around Godot, GDScript,
and physics simulation are bonus. The workflow generalizes to any
domain where I have deep design intent but the implementation layer
used to be a hard wall.

That generalization is what I actually got out of this. The game is
the proof, not the product.

## The three-layer workflow

What I ended up building, over the course of these sessions:

**Claude.ai chat as architect and thinking partner.** The
conversational web interface produces a different kind of thinking
than an IDE-embedded AI. It is reflective, exploratory, and works
well for design decisions, debugging strategy, and stepping back
from the work. A colleague suggested doing everything in VS Code
instead. He is not wrong about the efficiency tradeoff, but the
friction of switching tools is actually doing work for me. The chat
surface forces me to articulate the problem before any code is
touched.

**Claude Code as workhorse.** The terminal UI feels mechanical and
directive by design, and I leaned into that. It edits files, runs
commands, reads state, reports back. I started ascribing personality
to the chat side almost immediately and never once did the same for
Claude Code. That asymmetry was not a bug — it produced better
work, because directive prompts get directive execution.

**Godot MCP server for scene reads.** This was the biggest unlock
of the entire project. The MCP server gave Claude Code programmatic
access to scene structure, which let me drop the anxiety I had
around coding syntax. I did not have to know exactly what a `.tscn`
file looks like internally. The agent could read it and tell me.

The three layers divided labor cleanly: chat for thinking, Claude
Code for doing, MCP for inspecting. The boundaries were not always
obvious at the start — I had to discover them.

## When the workflow became the insight

The pivotal moment was Session 6.

I had been doing significant manual work in the Godot GUI, clicking
around to wire things up, because both Claude Code and the chat had
forgotten that the MCP server existed and could do the work
programmatically. I lost hours to manual GUI work. The exploration
of the Godot editor was not entirely wasted — I learned the tool —
but I was doing the wrong kind of work.

When I realized what had happened, I wrote `AGENTIC_FLOW.md`
mid-session to document the workflow I should have been running.
From that point on, every session loaded that document as part of
the bootstrap.

That was the moment I understood that **the workflow is a
first-class deliverable, not a side effect of doing the work**. The
game would eventually ship or not. The workflow would compound
across every future project, paid or otherwise.

## What worked

- **Three-layer division of labor.** Naming the layers made it
  obvious when I was using the wrong one for a task.
- **Resource-based architecture for game systems** (WeaponResource,
  HitArea3D, HurtArea3D). Decisions made in Session 6 paid off in
  every subsequent session.
- **The session wrap ritual.** "Wrap session" became a code word that
  triggered a specific, disciplined handoff: a Claude Code prompt to append
  session notes to SESSION_NOTES.md, plus a startup prompt for the next
  chat session. Nothing else. No drift, no extra prose, no scope creep
  into "let me also explain what we did." This ritual was critical. It
  forced clean context handoff between sessions and tied commits to
  meaningful milestones rather than arbitrary stopping points. Every
  session ended the same way, which meant every session began the same
  way, which meant the workflow had a heartbeat.

- **Milestone-based commits.** Code commits landed immediately when
  something worked. Session notes and documentation changes bundled into
  a single wrap commit at session end. This kept the git history readable
  as a portfolio artifact in itself — someone scanning the commit log can
  see the actual cadence of progress.
- **Living documentation.** `AGENTIC_FLOW.md`, `CLAUDE.md`,
  `SESSION_NOTES.md`, `STARTUP.md` all evolved across sessions. The
  documents got better with use because every new failure mode
  updated the relevant document.
- **Commit at milestones, restart Claude Code at commit.** Clean
  boundaries. Recoverable state. Every commit was a savepoint I
  could return to.

## What did not work the first time

- **I am the institutional memory of my own toolchain.** The AI
  tooling forgets its own capabilities mid-session. Claude Code
  forgot it had an MCP server. The chat forgot we had agreed on
  conventions. Every session bootstrap had to re-establish the
  state of the world. This is a real, structural property of
  working with current-gen AI tooling, not a quirk.
- **"Docs in the repo" does not mean "docs accessible to the
  agent."** I had to manually upload `SESSION_NOTES.md` into the
  Claude.ai project every time it changed locally. The chat does
  not point to my filesystem. This is still unsolved in my current
  setup and is the single biggest friction point that remains.
- **MCP capability drift.** What the MCP server could do at any
  given moment was not documented anywhere I could rely on. I had
  to test capabilities by trying them, getting failures, and
  falling back to text-based edits or GUI work. The Session 7 plan
  included an "MCP capability audit" task that never fully
  resolved.
- **Iterating on values instead of measuring them.** Several
  sessions burned time on tuning by feel when a diagnostic print
  would have given me the answer in one round trip. Documented as
  a rule in AGENTIC_FLOW.md after Session 6 reflection. Still hard
  to remember in the moment.

## What generalizes beyond game dev

The transferable insight, for any peer staff engineer reading this:

1. **AI tooling is forgetful. You are the persistent memory.** Write
   things down for the agent, not for yourself. Every project needs
   a `CLAUDE.md` (or equivalent) that loads context at session
   start.

2. **Different AI surfaces produce different work.** Conversational
   surfaces produce reflective work. Terminal surfaces produce
   directive work. Use both. Do not optimize for the single
   interface that wins on raw efficiency.

3. **The iterative loop is the leverage.** Passing information
   between a thinking partner, a doing partner, and your own
   judgement produces a synthesis that none of the three could
   produce alone. This is the part that is hardest to explain to
   someone who has not done it. It does not feel like "AI does
   work for me." It feels like a three-way conversation where I am
   the only one with continuous memory and final authority.

4. **The workflow outlives the project.** If you build something
   reusable as a side effect of building the project, you have
   actually delivered two things. Treat the workflow as a
   deliverable.

## Would I recommend this to another staff engineer?

Yes, with one specific framing: **try it on a project outside your
core expertise where the stakes are low enough to fail cheaply, but
the learning compounds.**

I would not have learned what I learned from this project if I had
applied agentic tooling to an EMR integration at work. The stakes
are too high, the consequences of agent error are too costly, and
the existing conventions in my professional codebase are too
ossified. A passion project in an unfamiliar engine was the right
sandbox.

I have only been doing this for 4 days. I do not have a clean
barometer of my own progress because my own self-judgement clouds
any objective read on the work. But the velocity feels real, and
the artifact exists.

## What I would do differently starting v2

- **Asset pipeline first, scene architecture second, code third.**
  Session 15's Mixamo-to-Humanoid remap consumed an entire session
  for a problem that better upstream decisions would have avoided.
- **State machine from day one.** v1 grew its state management
  ad-hoc across scripts. v2 starts with explicit state.
- **CharacterBody3D for the player, not RigidBody3D.** The orbit
  artifact is unfixable under the v1 architecture and that is the
  single thing I am most annoyed about as a player.
- **Define "feel parameters" early and expose all of them.** Every
  tunable value should be `@export`'d from the moment it is
  introduced. v1 retrofitted this in Session 13 and it should have
  been the default.
- **Discipline scope per session.** Several v1 sessions chased too much
  scope and ended with partial work that had to be cleaned up the next
  session. The wrap ritual helped close cleanly, but better in-session
  scope discipline would have helped more. v2 sessions should have a
  single named goal at the start and explicit deferral of anything that
  emerges mid-session unless it directly blocks the named goal.
- **Keep the three-layer workflow.** It works. Do not let v2's
  fresh start tempt me into rebuilding the workflow itself.
