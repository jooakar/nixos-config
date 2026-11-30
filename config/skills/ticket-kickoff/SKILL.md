---
name: ticket-kickoff
description: 'Start work from a Linear or GitHub ticket. Use when the user says "work on ENG-123", "pick up #45" or gives a ticket link to implement.'
---

# Ticket kickoff

The reference names the tracker: `ENG-123` or a linear.app link is Linear (MCP); `#123` or a github.com link is a GitHub issue (`gh`).

No code gets written until the user has confirmed an implementation plan. The goal is full confidence in the direction before work starts.

When the user said "full stop", skip the grilling: draft the plan in step 3, decide its open calls yourself, and list them in `full-stop`'s report.

1. **Read all of it**: description, comments, linked issues and PRs, and attached screenshots (Linear's `extract_images`). Comments often change the ask.
2. **Investigate** until you could implement it: read the code the change touches, the patterns and helpers it should reuse, the tests that cover it, and the history behind it (`git log -S`, linked PRs). Reproduce a bug before planning its fix. Facts are your job; dispatch subagents for broad sweeps.
3. **Draft the plan** and show it with `send_to_user`:
   - **Goal**: the outcome and acceptance criteria, in two lines.
   - **Approach**: the change in a few bullets, naming the files or modules and the existing code it builds on.
   - **Proof**: how you will show it works (test, reproduction, screenshot).
   - **Out of scope**: what the ticket could be read to include that you will leave out.
   - **Assumptions**: every call the ticket and code leave open that you made yourself.
4. **Grill** the plan with the `grilling` skill. The design tree's root is the plan: every approach choice with a real alternative, every assumption, every scope edge and any risk to existing behaviour is a question with your recommendation. Leave only choices that cannot change the result (names, file layout within the local style) to yourself. Done when the frontier is empty and the user has confirmed the final plan; restate it in full once answers change it.
5. **Claim it**: assign the ticket to the user and move it to In Progress.
6. **Branch** with the tracker's name, so the PR links back: Linear's `gitBranchName`, or `<number>-<slug>` for a GitHub issue. Reference the ticket in the PR (`Closes #123`, or the Linear key).
7. **Work** to the confirmed plan, handing over to `full-stop` if the user said so. The plan is the contract: when a fact you find contradicts it, stop and re-align with the user before building past it.
