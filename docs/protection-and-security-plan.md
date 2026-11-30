# Plan: protect main and turn on the free security features

Goal: every change to `main` goes through a pull request, on every repo
where GitHub allows it. Turn on Dependabot, code scanning and CI checks
on every repo that gets them free.

Facts checked on 2026-11-30 with `gh`. Nothing has been changed yet.

## What the Free plan allows

| Feature | Public repos | Private repos (muster) |
| --- | --- | --- |
| Repo rulesets and branch protection | Yes | No |
| Org-wide rulesets | No, needs GitHub Team | No |
| Dependency graph, Dependabot alerts, security updates, version updates | Yes | Yes |
| Secret scanning and push protection | Yes | No, needs Secret Protection |
| CodeQL code scanning, dependency review | Yes | No, needs Code Security |
| Private vulnerability reporting | Yes | No |
| Artifact attestations | Yes | No |
| GitHub Code Quality | No. It is a separate product with a per-committer license | No |
| Copilot code review | No. It uses Copilot premium requests | No |

Because org rulesets need GitHub Team, each public repo gets its own
ruleset. The commands below loop over the repos.

The six archived repos are read-only, so they need nothing.

## Today's branch rules, and what is wrong with them

| Repo | Rule today | Problem |
| --- | --- | --- |
| adapt | Classic protection: PR, admins included, required checks `docs`, `dependency-audit`, `test`, `test-min` | No job reports `test` or `test-min`. The test job is a matrix, so its checks are `test (0.115.*)` and `test (0.140.*)`. Every new PR waits forever, and admins cannot bypass it. Both test checks also fail on `main` today. |
| runit | Classic protection: PR, admins included, checks `tests (3.9)` to `tests (3.12)` | Works, but any change to the Python matrix blocks every PR until someone edits the rule |
| recut | Classic protection: PR, admins included, checks `test`, `wheel-smoke` | Works. Uses classic protection, unlike the rest |
| logsieve | Ruleset "Base" (no deletion, no force push, five bypass actors) and ruleset "McIndi SDLC ladder" on dev, qa, prod and main (PR, merge commits only, threads resolved, checks `unit`, `browser`, `promotion`) | main already needs a PR. "Base" repeats the ladder's rules and only adds bypass actors |
| project-armory | Ruleset "Code Quality Copilot review", disabled | Not free. Does nothing while disabled |
| 17 other public repos | None | Anyone with write access can push to main |

No workflow in an active repo pushes to `main`. mcindi.github.io deploys
Pages from an Actions artifact, so a PR rule does not break it. But the
site publishing routine (the mcindi-site-publish skill) commits to
`main` directly, so it must switch to a branch and PR first.

## Decisions (Cliff, 2026-11-30)

1. **Approvals: 0.** Cliff and Brian can each merge their own PR.
2. **Admin bypass: through a PR only** (`bypass_mode: pull_request`).
   Admins can merge a PR with failing checks, but can never push to
   `main`.
3. **muster: leave it unprotected.** It is private, so on Free it gets
   only the Dependabot features.
4. **adapt: fix the failing tests**, then require `test (0.115.*)` and
   `test (0.140.*)`.
5. **Site publishing: through a PR.** The mcindi-site-publish routine
   must push a branch and open a PR before mcindi.github.io gets its
   ruleset.

## Pilot: trailhead (2026-11-30)

Done:

- Step 2: Dependabot security updates, secret scanning, push
  protection, private vulnerability reporting, and CodeQL default setup
  with the extended suite. Alerts were already on.
- Step 3: ruleset "Default branch" (id 28428352). `GET
  repos/McIndi/trailhead/rules/branches/main` lists deletion,
  non_fast_forward and pull_request. Cliff tried a web edit of
  README.md on `main`. GitHub refused the commit ("You can't commit to
  main because it is a protected branch") and offered a branch and PR.
- Step 4: McIndi/trailhead#1 added `.github/dependabot.yml` and is
  merged. Dependabot then opened #3 (Actions) and #4 (pip).
- Step 5: McIndi/trailhead#2 (draft) adds CI through `python-ci.yml`,
  pinned to a commit SHA on this repo's PR branch. Its checks are `ci /
  test (Python 3.10)`, `ci / test (Python 3.12)`, `ci / test (Python
  3.14)` and `ci / audit`.

What the pilot found:

- `astral-sh/setup-uv@v10` does not exist, because astral publishes only
  full version tags. The runner resolves every action before a job
  starts, so every python-ci job failed in 2 seconds, even with uv off.
  Fixed by pinning a release SHA.
- CodeQL flagged `@org-defaults` on #2 as an unpinned reference. A tag
  such as `@v1` gets the same alert, because a tag can move. Callers and
  third-party actions now pin commit SHAs. See "Versions" in the README.
- CodeQL found two existing alerts in trailhead's `publish.yml`: its
  test and build jobs had no `permissions` block. McIndi/trailhead#5
  sets the workflow token to read-only. Expect the same alert on other
  repos when step 2 turns on CodeQL.

Still to do on trailhead:

- Merge #5, then review and merge #3 and #4.
- After this PR merges and `v1.0.0` is tagged, change #2 to that
  release's SHA, merge it, and add its four checks to the ruleset.

## Step 1: fix adapt first

Its rule blocks every PR, so fix it before adding more rules.

```sh
gh api -X DELETE repos/McIndi/adapt/branches/main/protection
```

Step 3 then gives adapt a ruleset with its real check names. If you
merge PRs to adapt before step 3, its `main` has no protection for that
time, so do steps 1 and 3 together.

## Step 2: turn on the free security features

Do the org defaults by hand in Org settings > Advanced Security (or Code
security) > Global settings, so new repos get them:

- Dependency graph, Dependabot alerts, Dependabot security updates
- Secret scanning and push protection (public repos)
- Private vulnerability reporting (public repos)

Then turn them on for the existing repos. For the public, active repos:

```sh
PUBLIC=$(gh repo list McIndi --visibility public --no-archived --limit 100 --json name -q '.[].name')
for r in $PUBLIC; do
  gh api -X PUT repos/McIndi/$r/vulnerability-alerts
  gh api -X PUT repos/McIndi/$r/automated-security-fixes
  gh api -X PUT repos/McIndi/$r/private-vulnerability-reporting
  gh api -X PATCH repos/McIndi/$r \
    -F 'security_and_analysis[secret_scanning][status]=enabled' \
    -F 'security_and_analysis[secret_scanning_push_protection][status]=enabled'
  gh api -X PATCH repos/McIndi/$r/code-scanning/default-setup \
    -f state=configured -f query_suite=extended
done
```

For muster, only the Dependabot features are free:

```sh
gh api -X PUT repos/McIndi/muster/vulnerability-alerts
gh api -X PUT repos/McIndi/muster/automated-security-fixes
```

CodeQL default setup finds the languages by itself (Python,
JavaScript and TypeScript, Actions). On a repo with none of them, such as
catalyst or project-garrison, it reports that and does nothing. A repo
that later calls the `codeql.yml` reusable workflow must turn default
setup off first, because the two cannot run together.

## Step 3: require a PR on main

Delete the classic rules, then add one ruleset per public repo from
[rulesets/default-branch.json](rulesets/default-branch.json). It blocks
deletion and force pushes, and requires a PR with 0 approvals.

```sh
for r in recut runit; do
  gh api -X DELETE repos/McIndi/$r/branches/main/protection
done

for r in $PUBLIC; do
  gh api -X POST repos/McIndi/$r/rulesets --input docs/rulesets/default-branch.json
done
```

Then add the required checks per repo. These names come from the latest
check runs on `main`:

| Repo | Required checks to add |
| --- | --- |
| adapt | `docs`, `dependency-audit`; add `test (0.115.*)`, `test (0.140.*)` once they pass |
| recut | `test`, `wheel-smoke` |
| runit | `tests (3.9)`, `tests (3.10)`, `tests (3.11)`, `tests (3.12)` |
| Others | None yet. Add them in step 5 as each repo gets CI |

Add checks in the repo's Settings > Rules > Rulesets > Default branch >
Require status checks, or with `gh api -X PUT
repos/McIndi/REPO/rulesets/ID --input FILE` and a JSON file that adds a
`required_status_checks` rule.

logsieve: its ladder ruleset already requires a PR on `main`. Delete the
"Base" ruleset (it only adds bypass actors) and skip the new ruleset, or
add the new one and keep the ladder for dev, qa and prod.

project-armory: delete the disabled Copilot ruleset.

```sh
gh api -X DELETE repos/McIndi/logsieve/rulesets/24493684
gh api -X DELETE repos/McIndi/project-armory/rulesets/19245604
```

Test it: on one repo, try to push a commit straight to `main`. The push
must fail with a message that the branch needs a pull request.

## Step 4: Dependabot version updates

Alerts and security updates (step 2) need no file. Version updates need
`.github/dependabot.yml` in each repo. Start from
[dependabot-example.yml](dependabot-example.yml) and keep the
ecosystems that apply. Each file goes in through a PR, which also tests
the step 3 rule.

| Repo | Ecosystems |
| --- | --- |
| adapt, mcindi.github.io | Has a config already |
| mast3 | uv, github-actions |
| `delve` | pip, npm, docker, github-actions |
| SIEMatic, muster | pip, docker, github-actions |
| example_reservation_agent | pip and docker in `/agent` and `/tool`, github-actions |
| runit, recut, trailhead, pki_workbench, django-mega-tutorial | pip, github-actions (django-mega-tutorial: also docker) |
| ans_dev_sandbox_playbook, ans_dev_sandbox_role | pip, github-actions (playbook: also docker for its Containerfile) |
| logsieve | github-actions |
| webutils | npm |
| FamilyMan | pip |
| project-armory | docker, helm |
| catalyst, project-garrison, plugins_in_python | Nothing to update. Alerts only |
| .github | Added in this branch |

## Step 5: code quality checks on every PR

"Code quality tests" here means tests and lint, plus security checks, that run
in CI and block a PR when they fail. All are free on public repos.

1. CodeQL: done by default setup in step 2.
2. Dependency review: add the `mcindi-dependency-review` template to each
   public repo with a manifest.
3. Tests and lint: add the `mcindi-python-ci` template where there is no
   CI on pull requests today: trailhead, pki_workbench, FamilyMan.
   Keep the existing CI in the repos that already run it on PRs, such as
   mast3, adapt, runit, recut and logsieve. `delve` runs its tests only
   after a push to main, so move its test jobs to run on pull requests too.
4. When a repo's checks pass on `main`, add them as required checks in
   its ruleset.
5. Optional: add a "Require code scanning results" rule to the ruleset,
   so a PR with a new high or critical CodeQL alert cannot merge.

## Step 6: check the result

```sh
for r in $PUBLIC; do
  printf '%s rulesets=%s ' "$r" "$(gh api repos/McIndi/$r/rulesets -q length)"
  printf 'alerts=%s ' "$(gh api repos/McIndi/$r/vulnerability-alerts --silent 2>/dev/null && echo on || echo off)"
  printf 'pvr=%s ' "$(gh api repos/McIndi/$r/private-vulnerability-reporting -q .enabled)"
  printf 'codeql=%s\n' "$(gh api repos/McIndi/$r/code-scanning/default-setup -q .state)"
done
```

Each public repo should show at least one ruleset, alerts on, pvr true
and codeql configured. Rerun the inventory in
[repo-inventory.md](repo-inventory.md) and commit the new tables.

## Order and time

| Step | Who | Time | Can undo |
| --- | --- | --- | --- |
| Decisions | Cliff and Brian | 15 min | Not applicable |
| 1 and 3 together (rules) | One admin, by script | 30 min | Yes: delete the ruleset |
| 2 (security features) | One admin, by script and org settings | 20 min | Yes: PUT becomes DELETE, enabled becomes disabled |
| 4 (Dependabot files) | PRs, about 16 repos | 1 to 2 h | Yes: delete the file |
| 5 (CI and required checks) | PRs, repo by repo | Spread over a week or two | Yes |
| 6 (check) | Anyone | 10 min | Not applicable |

Do one repo end to end first. trailhead is a good pilot: it is public,
has no rules today, and has no CI on pull requests.
