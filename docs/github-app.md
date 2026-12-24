# Give Santa his own identity: a GitHub App

Santa Bear should not review as you. If he uses your token, his approvals
look like yours, he can do anything you can (push, merge, delete), and you
can't tell his work from your own in the history. A GitHub App fixes all
three: reviews are signed `santa-bear[bot]`, and he gets only the
permissions you give him.

## 1. Create the App

**The quick way: a link that fills in the form.** Change `YOURNAME` and
open it. GitHub's form opens with the name, webhook and permissions below
already set; check them against the table, then **Create GitHub App**.

```
https://github.com/settings/apps/new?name=santa-bear-YOURNAME&description=Reviews%20pull%20requests%20twice&url=https://github.com/kurtn718/santa-bear&public=false&webhook_active=false&pull_requests=write&contents=read&issues=write&checks=read&statuses=read
```

For an organization, use
`https://github.com/organizations/YOURORG/settings/apps/new?` with the
same parameters.

**Or by hand:**

1. Open **https://github.com/settings/apps/new**. (By clicking: your avatar →
   **Settings** → **Developer settings**, at the very bottom of the left
   sidebar → **GitHub Apps** → **New GitHub App**. Not "Applications",
   which lists the Apps you've installed.)
   For an organization: the org's **Settings** → **Developer settings**.
2. **GitHub App name:** something unique, e.g. `santa-bear-<yourname>`.
   This becomes `<name>[bot]` on every review.
3. **Homepage URL:** anything, e.g. this repo's URL.
4. **Webhook:** uncheck **Active**. Santa polls; he doesn't need events.
5. **Repository permissions.** Give him exactly these:

   | Permission | Access | Why |
   |---|---|---|
   | Pull requests | Read and write | read PRs, post reviews |
   | Contents | Read-only | read the code and check out branches |
   | Issues | Read and write | file "a risk with an owner" |
   | Checks / Commit statuses | Read-only | see whether CI is green |
   | Metadata | Read-only | required |

   **Not** Contents: write. A reviewer that can't push can't "just fix it"
   and approve his own fix.
6. **Where can this GitHub App be installed?** Only on this account.
7. **Create GitHub App.**

### Give him his face

Either way, once the App exists: on its page (**General**), scroll to
**Display information** → **Upload a logo** → pick
[`assets/santa-bear-app-icon.png`](../assets/santa-bear-app-icon.png) →
**Set new avatar**. The form can't take a logo before the App exists, so
this is always a second step. Without it his reviews show a generic icon.

## 2. Get the key and the IDs

- On the App's page, note the **App ID** (a number).
- Scroll to **Private keys** → **Generate a private key**. A `.pem` file
  downloads. Store it somewhere only you can read:

  ```bash
  mkdir -p ~/.config/santa-bear && chmod 700 ~/.config/santa-bear
  mv ~/Downloads/santa-bear-*.private-key.pem ~/.config/santa-bear/key.pem
  chmod 600 ~/.config/santa-bear/key.pem
  ```

## 3. Install it on your repositories

App page → **Install App** → your account → **Only select repositories** →
pick the ones Santa reviews.

## 4. Configure `santa-gh`

```bash
cat > ~/.config/santa-bear/env <<'EOF'
SANTA_APP_ID=123456
SANTA_APP_KEY=$HOME/.config/santa-bear/key.pem
SANTA_REPO=you/your-repo
EOF
chmod 600 ~/.config/santa-bear/env
cp scripts/santa-gh ~/.local/bin/ && chmod +x ~/.local/bin/santa-gh
santa-gh api /installation/repositories --jq '.repositories[].full_name'
```

The last line should list the repositories you installed him on.

## Notes

- Installation tokens last **one hour**. `santa-gh` mints a fresh one on
  every call, so a long review session never runs on an expired token.
- GitHub never lets an identity approve its own pull request, and Santa's
  prompt says the same. Keep the builders on a different identity (their
  own App, or you).
- Whether an App's approval counts toward a branch protection rule's
  "required approvals" depends on your settings. Check it on a test PR
  before you rely on it.
- Treat the `.pem` like a password. Rotate it on the App page if it ever
  leaks.
