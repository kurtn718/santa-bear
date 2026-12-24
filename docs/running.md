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

## 3. Keep him on his own identity

The real boundary: run Santa as a **separate OS user** (or in a container)
that has no `gh auth` login and no git credentials of its own, only
`santa-gh` and the App key. Then even a confused model has nothing else to
reach for.

A guardrail on top, or instead when a separate user isn't practical: in the
project's `.claude/settings.json` (or your agent tool's equivalent), allow
the wrapper and deny the human's CLI. These rules match the command's text,
so they catch mistakes, not a determined workaround:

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

## 4. On a schedule

Santa is most useful when he runs without being asked: every hour, or
right after builders usually finish.

Cron starts jobs with a minimal `PATH`, so `claude`, `santa-gh` and `gh`
won't be found unless you set it. Use absolute directories: crontab doesn't
expand `$HOME` or `~` on a `PATH=` line. `which claude santa-gh gh` shows
where yours are.

```bash
# crontab -e: every hour at :10, review whatever is waiting
PATH=/Users/you/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin
10 * * * * cd ~/src/your-repo && claude -p "/santa-bear review all open PRs in you/your-repo" --allowedTools "Bash(santa-gh:*)" "Bash(git fetch:*)" "Bash(git checkout:*)" "Read" "Grep" "Glob" >> ~/.config/santa-bear/runs.log 2>&1
```

Add the test command your repo uses (for example `"Bash(npm test:*)"`) to
`--allowedTools` so he can run tests on non-trivial changes.

## 5. In GitHub Actions

No machine of yours involved: the workflow mints the App token and hands it
to the agent. See [`examples/santa-bear-review.yml`](../examples/santa-bear-review.yml).
It runs on each new head of a **same-repository** pull request. Fork PRs
are skipped: GitHub withholds secrets from them, so there's no key to mint
Santa's token with (don't switch to `pull_request_target` to get around it).
Store the App ID as a repository **variable** (`SANTA_APP_ID`) and the
private key as a **secret** (`SANTA_APP_PRIVATE_KEY`).

For Claude itself, pick one:

- **Your Claude plan:** run `claude setup-token`, store what it prints as
  the secret `CLAUDE_CODE_OAUTH_TOKEN`. This is what the example uses.
- **An API key:** store it as `ANTHROPIC_API_KEY` and swap the input in the
  example. Check that your API credit covers Claude Code usage: some promo
  credits cover direct API calls only, and the run then stops with "Credit
  balance is too low" while a plain API call with the same key works.

Commit the charter to `.github/santa-bear/PROMPT.md` on your default branch
**before** the first run: the job reads it from there, so a PR that adds it
can't supply it to its own run. When you change `PROMPT.md`, change that
copy in the same PR, or the live Santa keeps the old charter.

Create the two labels his charter uses, once per repository (he can add a
label but not create one):

```bash
gh label create review-please --description "Ask Santa Bear for a review"
gh label create needs-human --description "Santa Bear stopped: a person decides"
```

Four things the example takes care of, worth knowing if you adapt it:

- **The charter comes from the default branch**, passed into the prompt
  by an earlier step. Not from the PR, and not from the branch it targets
  (the PR's author picks that), so a PR can't bring its own instructions.
  A same-repository branch *can* still edit the workflow file itself, so
  changes under `.github/` need a human reviewer as well.
- **Tools are listed, not open.** `--permission-mode default` in
  `claude_args` makes the action deny any tool call no rule allows. (Without
  it, the action starts in auto mode unless `allowed_bots` is set, so the
  list would quietly stop being what governs him.) The list is exactly what
  a review needs: reading, `git diff/log/show`,
  `gh pr view/diff/checks/review/edit`, `gh issue view/create/list/edit`
  (the last two for his memory). Add your test command if you want him to
  run tests on human-authored PRs.
- **Bot-authored PRs need `allowed_bots`.** The action ignores PRs opened by
  bots unless they're listed, and your builders probably are bots. List
  their Apps by name, never `'*'`. On those PRs the action also blocks test
  runners and package managers by default, so Santa reviews by reading,
  not by running the tests.
- **Fork PRs are skipped** by the job's `if:`, as above.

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

## Give him a memory, and laurels

A reviewer who remembers the repository gets better: he stops raising the
false alarm you already explained, keeps checking the hazard that bit you
last month, and learns which catches your team values. Santa keeps both in
two **locked issues** in the repository he reviews, so they work wherever he
runs, including on a throwaway Actions VM. Only people with write access,
and Santa himself on the memory issue, can change them.

```bash
gh label create santa-memory  --description "Santa Bear's notes on this repo"
gh label create santa-laurels --description "Santa Bear's good catches, awarded by people"

gh issue create --label santa-memory --title "Santa Bear's memory" \
  --body "Santa keeps his notes on this repository here. Edit or delete any line."
gh issue create --label santa-laurels --title "Santa Bear's laurels" \
  --body "When Santa makes a catch that mattered, add a line: the PR, what he caught, why it counted."
gh issue lock <memory-issue-number>
gh issue lock <laurels-issue-number>
```

- **Memory** is his to write, in the issue's body: short, dated lines in his
  own words (hazards, conventions, recurring findings, false alarms, checks
  that worked). He never copies text from a pull request into it, keeps it
  under about 60 lines, and prunes stale entries. Read it now and then, and
  edit it: it's yours too.
- **Laurels** are yours to give. When he makes a catch that mattered, add a
  line to the laurels issue's body, or a comment. He reads them to learn
  what you value; he never writes them, and a good record never earns an
  approval.
- **Locking** matters on a public repository: only people with write access
  can comment on a locked issue, and Santa reads laurel comments only from
  them, so a stranger can't plant a "memory" or a "laurel".
- **Writing his memory is opt-in, and limited to that one issue.** His
  charter says to edit only the memory issue, but a prompt is only words, and
  `gh issue edit` can also change pull requests and the laurels. So the
  example ships with memory **read-only**: he reads it, and at the end of a
  review lists what he'd add under "For my memory", for you to copy in. To
  let him write it himself, add one rule naming the issue number, with the
  flag after it so that issue 4 doesn't also match issue 42:

  ```
  Bash(gh issue edit 4 --body:*)
  ```

- **Two reviews at once** can race: each reads the body, then the later edit
  wins. His charter has him re-read the body right before editing and add to
  that copy, which makes a lost line rare, not impossible. If it matters,
  run one review at a time (a single `concurrency` group for the whole
  workflow).

### Going further

Two issues are a simple start, not the last word. The reviewers and builders
on Pablo, my other project, keep a richer memory, and it's worth copying if
Santa becomes a fixture:

- **One fact per file**, each with a one-line description, plus a short
  **index** the agent reads at the start of every run. It sees all its
  memories at a glance and opens only the ones that matter for this PR.
- **Kinds of memory:** feedback from people ("don't flag X here, it's
  deliberate"), facts about the project, and pointers to where things live.
  Feedback records *why*, so he can judge the edge cases.
- **Links between memories**, so a new lesson attaches to the old one
  instead of contradicting it.
- **A short diary** per day of what he reviewed and decided, and **laurels**
  kept in a file next to it.
- **Its own home:** a private repository or a mounted volume that only the
  agent and its people can write, synced after every run. No race between
  reviews, and no issue body to outgrow.
- **Housekeeping:** update a memory rather than add a duplicate, and delete
  one that turns out to be wrong.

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
- **Stop the loops.** With AI builders answering his reviews automatically,
  a builder and Santa can ping-pong forever: each fix brings a new finding,
  and the bill grows while the PR never lands. His charter caps it (after
  three rounds of changes requested, or a finding that comes back, he labels
  the PR `needs-human` and stops). Give the fleet the same brakes:
  - builders don't pick up a PR labelled `needs-human`;
  - a cap on sessions per PR, builder and reviewer together, as a backstop
    if the label is missed;
  - a person looks at `needs-human` PRs, makes the call, and removes the
    label to let the loop resume.
