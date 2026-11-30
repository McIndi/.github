# Org settings that are not files

Some defaults live in GitHub settings, not in this repo. This page lists
what we recommend, what is set today (2026-11-30), and the command or
page that changes it. Nothing here has been changed. Cliff or Brian
decides each item.

The org is on the GitHub Free plan. That limits some items, as noted.

## Security features

| Setting | Today | Recommendation | Where |
| --- | --- | --- | --- |
| Private vulnerability reporting | On for project-armory only | On for every public repo, and for new repos | Org settings > Code security > Global settings, or per repo below |
| Dependabot alerts | Off on 6 public repos (ans_dev_sandbox_playbook, ans_dev_sandbox_role, logsieve, mast3, runit, SIEMatic) and on new repos | On for all repos and new repos | Org settings > Code security |
| Dependabot security updates | Off everywhere | On for public, active repos | Org settings > Code security |
| Dependency graph | Off for new repos | On. Dependency review needs it | Org settings > Code security |
| Secret scanning and push protection | Reported as disabled on every repo | On for public repos. Both are free there | Org settings > Code security |
| Two-factor authentication | Not required | Require it. The org has three members | Org settings > Authentication security |

The SECURITY.md default in this repo points reporters to the **Report a
vulnerability** button first. That button only shows where private
vulnerability reporting is on, so turn that on before or soon after this
repo merges.

Per repo, with `gh`:

```sh
gh api -X PUT repos/McIndi/REPO/private-vulnerability-reporting
gh api -X PUT repos/McIndi/REPO/vulnerability-alerts
gh api -X PUT repos/McIndi/REPO/automated-security-fixes
gh api -X PATCH repos/McIndi/REPO \
  -F 'security_and_analysis[secret_scanning][status]=enabled' \
  -F 'security_and_analysis[secret_scanning_push_protection][status]=enabled'
```

Code scanning: public repos can use CodeQL **default setup** (Security
tab > Code scanning > Set up > Default) with no workflow file. Use the
`codeql.yml` reusable workflow instead when a repo needs the
`security-extended` suite or a schedule you control.

## Branch rules

Today adapt, recut and runit use classic branch protection on `main`.
logsieve has two rulesets. The other public repos have no rules.

Org-level rulesets need the GitHub Team plan. On Free, add a ruleset to
each public repo. `rulesets/default-branch.json` blocks deletion and force
pushes on the default branch and requires a pull request with no required
approvals, so either maintainer can merge their own PR. Repository admins
can bypass it through a pull request.

```sh
gh api -X POST repos/McIndi/REPO/rulesets --input docs/rulesets/default-branch.json
```

Add required status checks per repo, because the check names differ. For
a repo that calls `python-ci.yml` from a job named `ci`, the checks are
named like `ci / test (Python 3.13)`.

Private repos on the Free plan cannot have rulesets or branch protection.

## Actions

The Actions policy could not be read with the current `gh` token (it needs
the `admin:org` scope). Check these in Org settings > Actions > General:

- Allow actions and reusable workflows from `McIndi/*`, GitHub, and
  verified creators, or allow all actions. The reusable workflows here use
  actions from `actions/*`, `github/*`, `docker/*`, `azure/*`,
  `astral-sh/*` and `pypa/*`.
- Set the default `GITHUB_TOKEN` permission to read-only. The workflow
  templates grant each job the write permissions it needs.
- Require approval for workflow runs from first-time outside
  contributors.

## Release environments

The PyPI release template publishes from two environments, `testpypi`
and `pypi`. Environments with required reviewers are free on public repos.
Create both in each repo that releases to PyPI, and add a required
reviewer on `pypi` if a person should approve each release.

## CODEOWNERS

CODEOWNERS is not inherited from this repo. The org has an `owners` team
and a `teamadminmast` team. A repo that wants review requests sent
automatically can add `.github/CODEOWNERS`:

```text
* @McIndi/owners
```
