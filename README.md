# McIndi/.github

Shared defaults for every repository in the McIndi org. Each repo can
override any of them.

This repo holds four kinds of defaults:

| What | Where | How a repo gets it | How a repo overrides it |
| --- | --- | --- | --- |
| Org profile page | `profile/README.md` | Shown on github.com/McIndi | Not per repo |
| Community health files | Root and `.github/` | Automatic, when the repo has no file of that type | Add its own file |
| Reusable workflows | `.github/workflows/` | The repo adds a short caller workflow | Change the inputs, or write its own workflow |
| Workflow templates | `workflow-templates/` | Actions tab > New workflow > "By McIndi" | Edit the copy after it is added |

Settings that are not files (security features, rulesets, Actions policy)
are in [docs/org-setup.md](docs/org-setup.md). The state of every repo on
2026-11-30 is in [docs/repo-inventory.md](docs/repo-inventory.md).

## Community health files

GitHub looks for each of these files in a repo's `.github/` folder, then
its root, then its `docs/` folder. If it finds none, it uses the copy in
this repo.

| File | Default here |
| --- | --- |
| Issue forms and `config.yml` | `.github/ISSUE_TEMPLATE/`: bug report, feature request, links to the security policy and to mcindi.com |
| Pull request template | `.github/pull_request_template.md` |
| `SECURITY.md` | Private vulnerability reporting first, then security@mcindi.com |
| `CONTRIBUTING.md` | Issue first for big changes, tests with each change, CI must pass |
| `CODE_OF_CONDUCT.md` | Contributor Covenant 2.1 by reference, reports to security@mcindi.com |
| `SUPPORT.md` | Where to ask, and commercial support from McIndi |

To override a default, add a file of the same type to the repo. The
repo's file wins and the default is ignored for that repo. For issue
templates, the unit is the whole folder: a repo with its own
`.github/ISSUE_TEMPLATE/` folder gets none of the default forms and none
of the default `config.yml`.

The defaults do not show up in a repo's file list or in a clone. GitHub
shows them on the repo's Issues, Pull requests and Security pages, and
in its Community profile.

There is no `FUNDING.yml` because McIndi has no sponsor account. Add one
here with a single line, such as `github: [McIndi]`, when there is.

These are not inherited, so this repo cannot set a default for them:
`LICENSE`, `CODEOWNERS`, `.github/dependabot.yml` and workflows.
[docs/dependabot-example.yml](docs/dependabot-example.yml) is a starting
point for Dependabot.

## Reusable workflows

A repo calls a reusable workflow from a job, and passes inputs to change
it:

```yaml
jobs:
  ci:
    uses: McIndi/.github/.github/workflows/python-ci.yml@<commit SHA> # v1.0.0
    with:
      python-versions: '["3.13", "3.14"]'
      lint: ruff check .
```

| Workflow | What it does | Main inputs | Based on |
| --- | --- | --- | --- |
| `python-ci.yml` | Optional lint, tests on a Python matrix, pip-audit | `python-versions`, `install`, `lint`, `test`, `audit`, `use-uv`, `working-directory` | adapt `test.yml`, mast3 `tests.yml` and `audit.yml` |
| `codeql.yml` | CodeQL with the `security-extended` suite | `languages`, `queries` | New |
| `dependency-review.yml` | Fails a PR that adds a vulnerable dependency | `fail-on-severity`, `deny-licenses` | New |
| `container.yml` | Multi-arch image to GHCR with SBOM, provenance and a signed attestation | `image`, `file`, `platforms`, `push`, `build-args`, `tags` | adapt `publish-image.yml`, SIEMatic `image.yml` |
| `python-build.yml` | Checks the tag against pyproject.toml, then builds and attests the sdist and wheel | `python-version`, `tag-prefix`, `build`, `working-directory` | trailhead `publish.yml`, adapt `publish-pypi.yml` |
| `helm-chart.yml` | Helm lint and helm-unittest; on a `chart-v*` tag, push to GHCR as OCI | `chart`, `push`, `registry`, `tag-prefix` | adapt `helm-ci.yml` and `publish-chart.yml` |

Each workflow file starts with a comment that shows a full caller and the
permissions it needs. A caller must grant those permissions on its job,
because a called workflow can only lower them.

Override in this order:

1. Change an input.
2. Add your own job next to the shared one in the same workflow file. For
   example, adapt keeps its kind install tests and calls `helm-chart.yml`
   for the rest.
3. Stop calling the shared workflow and write your own. Nothing breaks.

### PyPI releases

PyPI trusted publishing does not work from inside a reusable workflow
(see the pypa/gh-action-pypi-publish README). So `python-build.yml` only
builds, and the publish jobs live in the caller. The
`mcindi-pypi-release.yml` template has the whole chain: tests, build,
TestPyPI, then PyPI, on a `v*` tag. The trusted publisher on PyPI names
the caller's file, for example `release.yml`, and the environment.

### Versions

Callers pin the commit SHA of a release, with the release tag in a
comment:

```yaml
uses: McIndi/.github/.github/workflows/python-ci.yml@<commit SHA> # v1.0.0
```

A tag such as `@v1` can be moved to other code, so CodeQL reports it as
an "Unpinned tag" alert. A SHA cannot change. Dependabot in each repo
(the `github-actions` ecosystem) reads the comment, and opens a PR with
the new SHA and comment when this repo publishes a newer tag.

To release:

1. Merge the change to `main`.
2. Tag the merge commit with the next version and push the tag. Never
   move or reuse a version tag. A change that breaks a caller gets a new
   major version, such as `v2.0.0`.

   ```sh
   git tag v1.1.0 && git push origin v1.1.0
   ```

3. Run `scripts/pin-templates.sh v1.1.0`, then merge the changed
   templates through a PR. New callers then start from that release.

The third-party actions inside the reusable workflows are pinned the same
way. `actions/*` and `github/*` actions keep their major tags, because
CodeQL treats those owners as trusted.

## Workflow templates

The files in `workflow-templates/` show up in each repo's Actions tab
under New workflow > "By McIndi". Each one is a short caller of a reusable
workflow, with its permissions and inputs filled in. A `.properties.json`
file next to each template sets its name and description, plus the files
that make GitHub suggest it, such as `pyproject.toml` or `Dockerfile`.

| Template | Calls |
| --- | --- |
| McIndi Python CI | `python-ci.yml` |
| McIndi CodeQL | `codeql.yml` |
| McIndi dependency review | `dependency-review.yml` |
| McIndi container image | `container.yml` |
| McIndi PyPI release | `python-ci.yml`, `python-build.yml`, then publishes |
| McIndi Helm chart | `helm-chart.yml` |

## Checks on this repo

`.github/workflows/self-test.yml` runs actionlint on the reusable
workflows and templates, and checks that every template has a properties
file. `.github/dependabot.yml` keeps the actions they use up to date.
