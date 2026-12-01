# McIndi repository inventory

Taken on 2026-11-30 with `gh` against the McIndi org on GitHub. The org is on the GitHub Free plan. It has 28 repositories: 22 public and 6 private. Six are archived, and five of those are private.

## Repositories and stacks

| Repository | Visibility | Archived | Language | Default branch | License | Stack |
| --- | --- | --- | --- | --- | --- | --- |
| .github | public | - | - | main | - | Community files only |
| adapt | public | - | Python | main | MIT | Python (pyproject), Docker, Helm |
| ans_dev_sandbox_playbook | public | - | Python | main | MIT | Ansible (Molecule), Containerfile |
| ans_dev_sandbox_role | public | - | Python | main | MIT | Ansible (Molecule) |
| catalyst | public | - | Shell | main | - | Shell, Ansible |
| delve | public | - | Python | main | AGPL-3.0 | Python (pyproject, requirements), Node build, Docker |
| django-mega-tutorial | public | - | Python | main | - | Python (pyproject, Django), Docker, pre-commit |
| example_reservation_agent | public | - | Python | main | - | Python (requirements), Docker |
| FamilyMan | public | - | Python | main | MIT | Python (requirements, Django) |
| logsieve | public | - | JavaScript | main | MIT | Static HTML, CSS, JS |
| mast3 | public | - | Python | main | GPL-3.0 | Python (pyproject, uv.lock), test Containerfile |
| mcindi.github.io | public | - | HTML | main | - | Pelican static site (Python requirements) |
| muster | private | - | Python | main | - | Python (pyproject), Docker |
| pki_workbench | public | - | Python | main | GPL-3.0 | Python (pyproject, Django) |
| plugins_in_python | public | - | - | main | MIT | None (README only) |
| project-armory | public | - | Jinja | main | MIT | Ansible, Helm, Docker |
| project-garrison | public | - | Jinja | main | MIT | Ansible |
| recut | public | - | Python | main | - | Python (pyproject) |
| runit | public | - | Python | main | Other (custom) | Python (pyproject, setuptools_scm) |
| SIEMatic | public | - | Python | main | Other (custom) | Python (requirements, Django), Docker |
| trailhead | public | - | Python | main | MIT | Python (pyproject) |
| webutils | public | - | JavaScript | main | MIT | Node (package.json), static JS |
| django-btf | public | yes | Python | main | - | Python (pyproject, Django) |
| dpi | private | yes | Python | master | - | Python (legacy Splunk app) |
| dpi-TA | private | yes | Python | master | - | Python (legacy Splunk add-on) |
| logjurious | private | yes | Java | master | - | Java (Tomcat, log4j) |
| MastDemo | private | yes | Shell | master | - | Docker, shell |
| pymqi-splunk | private | yes | Python | master | - | Python (legacy) |

Five active repos have no license: mcindi.github.io, catalyst, recut, django-mega-tutorial and example_reservation_agent. muster and the archived repos have none either. A license is not a community health file, so this repo cannot supply a default one.

## Workflows and repository files

"yes" means the repo has its own copy in the root, `.github/` or `docs/`. A "-" in the issue template, PR template, SECURITY, CONTRIBUTING or code of conduct columns means the repo picks up the org default from this repo once this branch merges.

| Repository | CI workflows | Issue templates | PR template | SECURITY.md | CONTRIBUTING.md | CODE_OF_CONDUCT.md | Dependabot | CODEOWNERS | Branch protection or rulesets |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| .github | - | - | - | - | - | - | - | - | - |
| adapt | helm-ci.yml, pages.yml, publish-chart.yml, publish-image.yml, publish-pypi.yml, publish-testpypi.yml, test.yml | - | - | yes | - | - | yes | - | Classic protection: required checks, no force push |
| ans_dev_sandbox_playbook | molecule.yml, unit-tests.yml | - | - | - | - | - | - | - | - |
| ans_dev_sandbox_role | molecule.yml, unit-tests.yml | - | - | - | - | - | - | - | - |
| catalyst | - | - | - | - | - | - | - | - | - |
| delve | container-build.yml, pages.yml, release.yml | - | - | - | - | - | - | - | - |
| django-mega-tutorial | ci.yml | - | - | - | - | - | - | - | - |
| example_reservation_agent | build-and-push.yml | - | - | - | - | - | - | - | - |
| FamilyMan | - | - | - | - | - | - | - | - | - |
| logsieve | ci.yml, promotion.yml | - | - | - | - | - | - | - | 2 rulesets: Base, McIndi SDLC ladder |
| mast3 | audit.yml, release.yml, tests.yml | - | - | - | - | - | - | - | - |
| mcindi.github.io | pelican.yml | - | - | - | - | - | yes | - | - |
| muster | ci.yml | - | - | yes | - | - | - | - | n/a (private, Free plan) |
| pki_workbench | pages.yml | - | - | - | - | - | - | - | - |
| plugins_in_python | - | - | - | - | - | - | - | - | - |
| project-armory | - | - | - | - | - | - | - | - | 1 ruleset, disabled (Copilot review) |
| project-garrison | - | - | - | - | - | - | - | - | - |
| recut | ci.yml | - | - | - | - | - | - | - | Classic protection: required checks, no force push |
| runit | ci.yml, release.yml, testpypi.yml | - | - | - | - | - | - | - | Classic protection: required checks, no force push |
| SIEMatic | ci.yml, image.yml, pages.yml | - | - | yes | - | - | - | - | - |
| trailhead | pages.yml, publish.yml | - | - | - | - | - | - | - | - |
| webutils | - | - | - | - | - | - | - | - | - |
| django-btf | ci.yml | - | - | - | - | - | - | - | - |
| dpi | - | - | - | - | - | - | - | - | n/a (private, Free plan) |
| dpi-TA | - | - | - | - | - | - | - | - | n/a (private, Free plan) |
| logjurious | - | - | - | - | - | - | - | - | n/a (private, Free plan) |
| MastDemo | - | - | - | - | - | - | - | - | n/a (private, Free plan) |
| pymqi-splunk | - | - | - | - | - | - | - | - | n/a (private, Free plan) |

No repo has issue templates, a PR template, CONTRIBUTING.md, CODE_OF_CONDUCT.md, SUPPORT.md, FUNDING.yml or CODEOWNERS today. Three have SECURITY.md (adapt, SIEMatic, muster). Two have Dependabot config (adapt, mcindi.github.io). The GitHub Free plan allows neither rulesets nor branch protection on private repos.

## Security settings on public, active repos

The API reports secret scanning, push protection and Dependabot security updates as "disabled" on every repo.

| Repository | Dependabot alerts | Private vulnerability reporting |
| --- | --- | --- |
| .github | on | off |
| adapt | on | off |
| ans_dev_sandbox_playbook | off | off |
| ans_dev_sandbox_role | off | off |
| catalyst | on | off |
| delve | on | off |
| django-mega-tutorial | on | off |
| example_reservation_agent | on | off |
| FamilyMan | on | off |
| logsieve | off | off |
| mast3 | off | off |
| mcindi.github.io | on | off |
| pki_workbench | on | off |
| plugins_in_python | on | off |
| project-armory | on | on |
| project-garrison | on | off |
| recut | on | off |
| runit | off | off |
| SIEMatic | off | off |
| trailhead | on | off |
| webutils | on | off |

## What the existing workflows already do well

These are the sources for the reusable workflows in this repo.

| Pattern | Where it is today | Shared version |
| --- | --- | --- |
| Tests on push and PR, plus a pip-audit job | adapt `test.yml`; mast3 `tests.yml` and `audit.yml` | `python-ci.yml` |
| A release runs the same test workflow first (`uses: ./.github/workflows/test.yml`) | adapt `publish-*.yml`, mast3 `release.yml` | Template `mcindi-pypi-release.yml` calls `python-ci.yml` first |
| Tag must match the version in pyproject.toml | adapt `publish-pypi.yml`, mast3 `release.yml` | `python-build.yml` |
| PyPI trusted publishing, TestPyPI before PyPI | trailhead `publish.yml` (tag-driven); runit `testpypi.yml` and `release.yml` (workflow_run chain); adapt `publish-testpypi.yml` (manual) | Template `mcindi-pypi-release.yml` |
| Multi-arch image (amd64, arm64) to GHCR, latest only on a full release | adapt `publish-image.yml` | `container.yml` |
| Image SBOM, provenance `mode=max`, signed attestation pushed to the registry | SIEMatic `image.yml`; muster `ci.yml` (SBOM and provenance) | `container.yml` |
| Helm lint, helm-unittest, chart tag check, push to `oci://ghcr.io/mcindi/charts` | adapt `helm-ci.yml` and `publish-chart.yml` | `helm-chart.yml` |
| Grouped weekly Dependabot for pip, Actions and Docker | adapt `.github/dependabot.yml` | `docs/dependabot-example.yml` |

Adapt, trailhead and runit do not attest their images or packages today, and only adapt builds an image. The SBOM and attestation steps come from SIEMatic.

## Refresh this inventory

```sh
gh repo list McIndi --limit 200 --json name,visibility,isArchived,primaryLanguage,defaultBranchRef,licenseInfo
gh api "repos/McIndi/REPO/git/trees/BRANCH?recursive=1" -q ".tree[].path"
gh api repos/McIndi/REPO/rulesets
gh api repos/McIndi/REPO/branches/BRANCH/protection
gh api repos/McIndi/REPO/private-vulnerability-reporting
gh api repos/McIndi/REPO/vulnerability-alerts   # 204 means on, 404 means off
```
