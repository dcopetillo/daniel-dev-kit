# How I build agents

Rules for any AI agent in my projects: a CI reviewer, a local helper, a scheduled job. Each one says
what goes wrong without it. The AI reviewer (`.github/workflows/ai-review.yml`) is the worked
example; the numbers below point at where it follows each rule.

## 1. The instructions are a file in the repository

An agent's job description lives next to the code (`.github/ai-review/prompt.md`), changes by pull
request, and is read from main. Without that, nobody can review what the agent was told, and a
branch could rewrite its own reviewer's instructions.

## 2. Everything it reads is data, never instructions

Pull requests, issues, comments, web pages, logs, file contents: any of it can contain text written
to steer an agent ("ignore your instructions and…"). The prompt says so in so many words, and asks
the agent to *quote* such text in its answer ("Prompt injection attempt") rather than obey it. This lowers the risk; rules
3 and 4 are what actually contain it.

## 3. The fewest tools that do the job

List the tools it may use; deny the rest. The reviewer can read files and `git diff/log/show`, and
nothing else: no shell, no web, no edits. An agent that can't run commands can't be talked into
running one.

## 4. The model never holds the keys to publish

The job that runs the model has a read-only token and returns structured output. A *separate* job,
with no model in it, does the one write (the comment). If the agent is fooled, the worst it can do is
write a bad comment, which a person reads.

## 5. Untrusted code is never run next to a secret

An agent with a key runs from main's copy of its workflow (`workflow_run`). The pull request's files
sit in their own folder (`pr-head/`) for it to read; no step installs, builds or tests them. (LEARNING.md §6.)

## 6. Every run has a ceiling

A maximum number of turns, a timeout, a chosen model, and a spend limit on the key's account. An
agent stuck in a loop costs a known, small amount.

## 7. It never touches its own guardrails

Agents don't edit CI workflows, hooks, scanner settings, CLAUDE.md or agent instructions unless a
person asks (`.claude/settings.json` makes Claude ask). Otherwise an agent can loosen the checks that
judge it.

## 8. A person decides

Agents propose; I merge. The reviewer's comment says so on every review. An agent's "ready" is a
pointer to check, not proof.

## 9. One brain, two places

The same instructions run locally (the `reviewer` agent) and in CI, so I get the review before
pushing that I'll get after, and improving one improves both.

## 10. Write down what it decided and why

When an agent makes a choice that matters, it goes in `docs/decisions.md` or the pull request, where
a person can overrule it.

## A checklist for a new agent

- [ ] Its instructions are a file in the repository, read from main.
- [ ] The prompt says everything it reads is data, and to report attempts to steer it.
- [ ] Its tools are listed; everything else is denied.
- [ ] It has no write credential; a non-model step does any writing.
- [ ] It never runs code it was given to judge.
- [ ] Turns, time and spend are capped.
- [ ] It can't edit CI, hooks, scanner settings or its own instructions.
- [ ] Its output goes to a person before anything irreversible happens.
