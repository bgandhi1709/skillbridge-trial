# Adopt the Sarthi working cycle

We build with an AI agent, and we want its speed without giving up the quality bar a careful human team keeps. Speed without structure produces a new shape for every change, decisions nobody recorded, and reviews that catch the same miss twice. So the way we work is engineered: fixed roles, gates the human holds, and feedback loops that turn each miss into a check.

We adopt one working cycle (`docs/agents/workflow.md`): every change starts from an issue, is grilled and planned before code, is built test-first, verified for real, reviewed on three axes (standards, spec, performance), and closes with a retro that turns each miss into a check or a standard. The human holds every decision gate: the plan, the commit, the push, the merge. Decisions live in the repo (this folder, `GLOSSARY.md`, the decision log), so a fresh session reads the same record a teammate would.

Considered and rejected: letting the agent commit and push on its own (fast, but nobody reads the change before it lands), and keeping decisions in chat history (lost at every `/clear`).
