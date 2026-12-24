# Running Santa Bear, as Santa Bear

The prompt makes him a good reviewer. The identity makes his reviews his.
The rule underneath every option below: **the agent must reach GitHub only
through `santa-gh`, never through your own `gh` login.** Otherwise his
approvals are yours.

Pick whichever fits how you already run agents.

## 1. Claude Code skill (simplest)

```bash
mkdir -p ~/.claude/skills
cp -r skill/santa-bear ~/.claude/skills/
```

Then, in any Claude Code session: *"run santa-bear on you/your-repo"*, or
`/santa-bear`. The skill tells the model to use `santa-gh` for every GitHub
call and to stop rather than fall back to plain `gh`.

## 2. Claude Code subagent

```bash
mkdir -p .claude/agents
cp agents/santa-bear.md .claude/agents/
```

Your main agent can now hand a PR to Santa: *"have santa-bear review
PR 42"*. He runs in his own context, with read-only file tools plus Bash
for `santa-gh` and running tests.

## 3. Make it impossible, not just instructed

Instructions can be ignored; permissions can't. In the project's
`.claude/settings.json` (or your agent tool's equivalent), allow the wrapper
and deny the human's CLI:

```json
{
  "permissions": {
    "allow": ["Bash(santa-gh:*)"],
    "deny": ["Bash(gh:*)", "Bash(git push:*)"]
  }
}
```

Check that the deny rule really blocks `gh` and not `santa-gh` on your
version. That's why the wrapper's name doesn't start with `gh`.

Stronger still: run Santa as a **separate OS user** (or in a container)
that has no `gh auth` login and no git credentials of its own, only
`santa-gh` and the App key. Then even a confused model has nothing else to
reach for.

## 4. On a schedule

Santa is most useful when he runs without being asked: every hour, or
right after builders usually finish.

```bash
# crontab -e: every hour at :10, review whatever is waiting
10 * * * * cd ~/src/your-repo && claude -p "/santa-bear review all open PRs in you/your-repo" --allowedTools "Bash(santa-gh:*)" "Bash(git fetch:*)" "Bash(git checkout:*)" "Read" "Grep" "Glob" >> ~/.config/santa-bear/runs.log 2>&1
```

Add the test command your repo uses (for example `"Bash(npm test:*)"`) to
`--allowedTools` so he can run tests on non-trivial changes.

## 5. In GitHub Actions

No machine of yours involved: the workflow mints the App token and hands it
to the agent. See [`examples/santa-bear-review.yml`](../examples/santa-bear-review.yml).
It runs on every pull request event, so Santa reviews each new head.
Store the App ID as a repository **variable** (`SANTA_APP_ID`) and the
private key as a **secret** (`SANTA_APP_PRIVATE_KEY`).

## 6. Any other agent or LLM

Nothing here is Claude-specific:

- Give the model [`PROMPT.md`](../PROMPT.md) as its system prompt or
  instructions file (`AGENTS.md`, a custom GPT's instructions, your
  framework's system message).
- Put `santa-gh` on its PATH and tell it, in that prompt, to use
  `santa-gh` for all GitHub calls.
- Give it no other GitHub credential. If your tool can restrict commands,
  restrict it to `santa-gh`, `git fetch`, `git checkout` and your test
  command.

## Adapting him to your fleet

- **Point him at your acceptance criteria.** If your issues have a
  checklist or a "Done when" section, say so in the prompt. That's what the
  first pass checks against.
- **Name your hazards.** The second pass is generic. Add the two or three
  things that would really hurt in your product (money moving twice,
  personal data leaving, a migration you can't undo).
- **Keep the builders and the reviewer on different identities.** The
  whole point is a second set of eyes.
- **Let him say no.** If a "changes requested" never blocks a merge in
  practice, he's decoration. Make his approval required.
