# Santa Bear 🎅🧸

**A code reviewer for your AI agents. He checks everything twice.**

<img src="assets/santa-bear.jpg" alt="Santa Bear, a large teddy bear in a red velvet Santa suit, holding two small bears in candy-cane hats" width="360">

Santa Bear has been part of our family's Christmas since about 2016. This
year he got a job: he reviews every pull request the AI builders open on
[Dramellea](https://dramellea.com), my wife's reading app. Before that, he trained under Tom, the
reviewer on [Pablo](https://pablo.health), my other project. Yes, it's Tom the
cat (from Tom and Jerry). Jerry (a mouse) writes the code, and Tom (a cat) chases the code 😀

This repo is Santa's charter, packaged so you can give your own agents a
Santa Bear.

## What he does

Every open pull request without a review from him at its current commit
gets two passes:

1. **Does it do what was asked?** Every acceptance criterion in the issue,
   and tests that actually exercise the change.
2. **Would it hurt anyone?** Security, users' data and privacy, edge cases,
   migrations, and whether it breaks something somewhere else.

Then he approves, listing what he checked, or requests changes, with
numbered findings, each with `file:line`, how he knows, and the fix.

And the habits he learned from Tom:

- **Correct isn't the same as safe.** A PR can do exactly what was asked and
  still not be fit to merge.
- **Check, don't assert.** Every review names something he actually ran,
  not just something he read.
- **An approval lists what he checked,** so the next person knows what
  wasn't.
- **A claim the code doesn't keep is a finding.** Comments, docs and PR
  descriptions get read too.
- **A risk he can't fix becomes an issue with an owner,** not a comment
  that gets lost.
- **He never approves his own work.** He doesn't push code at all.

The full charter is [`PROMPT.md`](PROMPT.md).

See him at work on his own repo: in [PR #1](https://github.com/kurtn718/santa-bear/pull/1)
he reviewed his own arrival in four rounds, from "changes requested" to
approved, the last one from GitHub Actions.

## Get your own Santa Bear

1. **Give him an identity.** Create a GitHub App for him, so reviews are
   signed `santa-bear[bot]` and he can't push or merge:
   [docs/github-app.md](docs/github-app.md) (about 10 minutes).
2. **Install the wrapper.** [`scripts/santa-gh`](scripts/santa-gh) runs the
   GitHub CLI as the App, minting a fresh one-hour token on every call.
3. **Put him to work.** Pick one: [docs/running.md](docs/running.md).
   - a **Claude Code skill**: `cp -r skill/santa-bear ~/.claude/skills/`
   - a **Claude Code subagent**: `cp agents/santa-bear.md .claude/agents/`
   - **on a schedule** with `claude -p` and cron
   - in **GitHub Actions**: [`examples/santa-bear-review.yml`](examples/santa-bear-review.yml)
   - **any other agent**: use `PROMPT.md` as its instructions and give it
     only `santa-gh`

## What's in here

| Path | What |
|---|---|
| `PROMPT.md` | The charter. Edit this one. |
| `skill/santa-bear/SKILL.md` | Claude Code skill, built from `PROMPT.md` |
| `agents/santa-bear.md` | Claude Code subagent, built from `PROMPT.md` |
| `scripts/build.sh` | Rebuilds the two files above after you edit `PROMPT.md` |
| `scripts/santa-gh` | `gh`, as the Santa Bear GitHub App |
| `docs/github-app.md` | Creating the App, its permissions, the key |
| `docs/running.md` | Six ways to run him, and how to make the identity stick |
| `examples/santa-bear-review.yml` | A GitHub Actions workflow |
| `assets/` | His photo, a square App icon, and the repo's social preview |

## Make him yours

The two passes are general. The second pass gets much better when you add
the two or three things that would really hurt in *your* product: money
moving twice, personal data leaving, a migration you can't undo. Put them
in `PROMPT.md`, run `scripts/build.sh`, done.

The naughty-or-nice list turns out to be a pretty good code review process.

Merry Christmas. 🎄

## License

MIT. See [LICENSE](LICENSE).
