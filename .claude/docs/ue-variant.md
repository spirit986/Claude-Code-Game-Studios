# UE-only variant

This is Claude Code Game Studios with Unreal Engine only: the upstream template
with the Godot and Unity parts removed, `/setup-engine` defaulting to Unreal
Engine 5.8, and its own model and effort tiers. Upstream releases arrive as pull
requests, and `tools/ue/install.sh` copies the result into your UE project.

The upstream template and its author are credited in the
[Credit section of this variant's README](https://github.com/spirit986/Claude-Code-Game-Studios/blob/unreal-engine/README.md#credit),
and its licence, with the copyright notice, is `LICENSE` here and
`.claude/CCGS-LICENSE.txt` in an installed project.

## Branches

| Branch | Holds | Changed by |
|---|---|---|
| `main` | An exact copy of upstream's `main` | Only the Upstream sync workflow, by fast-forward |
| `unreal-engine` (default) | The UE-only variant | Pull requests: upstream syncs and your own changes |

- Never commit to `main`, and never merge `unreal-engine` into it.
- Merge pull requests into `unreal-engine` with a merge commit. Squash and rebase
  are turned off: a squashed sync loses the record of what was merged, and the
  next sync conflicts.
- Never hand-edit a file `convert.sh` rebuilds (listed below). Change
  `tools/ue/lib.sh` or `tools/ue/convert.sh`, run `bash tools/ue/convert.sh`, and
  commit. `bash tools/ue/convert.sh --check` says whether the branch matches what
  the script builds, and `sync.sh` refuses to run until it does.
- Put UE-only additions (agents, rules, docs) in new files. A file upstream does
  not have can never conflict.

## What differs from upstream

**Removed:** the 10 Godot and Unity agents, `docs/engine-reference/godot/` and
`unity/`, their test specs in `studio-tests/agents/engine/`,
`.claude/scripts/godot-parse-check.gd`,
`.claude/skills/setup-engine/references/godot-language-config.md`,
`production/.gdignore`, `SECURITY.md` (it sends reports upstream) and
`CONTRIBUTING.md` (upstream's review process: code owners, issues, release-note
credits). Also everything upstream keeps under `.github/`: its code owners,
funding button, issue and pull-request templates, and any workflow it adds
later. Only this variant's own files there stay (`UE_OWN_GITHUB`). The list is
`UE_DENY` in `tools/ue/lib.sh`. This keeps upstream's workflows off
`unreal-engine` and its pull requests; `main` still carries them (see
*Syncing with upstream*).

**Kept:** the Web engine. `/prototype`, `/start` and `/setup-engine` are built
around it. `install.sh` sets `engine.name: Unreal` in a project that has no
engine, so those skills take the Unreal route.

**Rebuilt by `tools/ue/convert.sh`** from upstream's copy at the release this
branch last merged, then edited:

| File | Change |
|---|---|
| `CLAUDE.md` | Unreal Engine 5.8 tech stack, the `@docs/engine-reference/unreal/VERSION.md` import, the agent count, and a note that only the Unreal specialists are installed |
| `.claude/skills/setup-engine/SKILL.md` | Unreal description, and no arguments means `/setup-engine unreal 5.8` instead of the Web default |
| `.claude/skills/setup-engine/references/7.5-scaffold.md` | The `.uproject` must sit at the repo root |
| `.claude/hooks/update-check.sh` | The new-release notice sends you to this repository and `install.sh`, not to upstream's upgrade steps |
| `.claude/settings.json` | Sonnet's effort (below) |
| `.claude/docs/model-tiers.md` | A generated summary of this tree's tiers at the top |
| `.claude/docs/agent-roster.md` | The Godot and Unity agents removed |
| `studio-tests/catalog.yaml` | The deleted agents' entries removed |
| `UPGRADING.md` | Its upgrade strategies, which merge or copy upstream into a project, replaced by a pointer to `install.sh`, and the release sections' steps for those strategies (`git checkout template/main -- …` and the *Strategy A* notes) removed; the rest of the release sections stays |
| `UPGRADING.md`, `CHANGELOG.md` | Upstream's links to itself become plain text: "upstream #N" for an issue or pull request |

**Set line by line by `tools/ue/convert.sh`:** the `model:` and `effort:` lines of
every skill and agent (from `tools/ue/model-pins.tsv`, else upstream's), and the
line that names an agent's tier in its director gates and test spec. The rest of
those files is not rebuilt, so your own edits to them survive a sync.

**Generated:** `README.md`, from `tools/ue/variant-readme.md`: what this variant
is, how to install and update it, the Configuration section of upstream's
README, and the credit to the upstream author. Edit the template, never
`README.md`. The list is `UE_GENERATED` in `tools/ue/lib.sh`.

**Upstream's name** appears only in the README's Credit section and the files
`UE_NAME_OK` in `tools/ue/lib.sh` lists (`LICENSE`, and upstream's own release
check and `/start` warning). `convert.sh --check` fails on any other mention,
so one a new release adds stops the sync until `convert.sh` rewrites it.

**Added:** `update-agent.sh`, `tools/ue/`, `.github/workflows/upstream-sync.yml` and
this file.

**Hand edits in upstream files:** 45 lines of UE 5.8 notes in five
`docs/engine-reference/unreal/` files (`PLUGINS.md`, `breaking-changes.md`,
`deprecated-apis.md`, `modules/audio.md`, `modules/rendering.md`). If upstream
changes the same lines, the sync stops and lists them for you.

## Model and effort

`update-agent.sh`, at the repository root, shows and changes them:

```bash
./update-agent.sh                                  # every agent, then every skill
./update-agent.sh --list-agents "producer,writer"
./update-agent.sh agents --update "producer,writer" --model opus --effort high
./update-agent.sh skills --update "code-review" --effort high   # keeps the model
./update-agent.sh agents --reset-all               # back to the session's; also: skills, all
./update-agent.sh all --reset-effort-only          # keeps the models; --reset-model-only keeps the efforts
./update-agent.sh --help
```

It edits the files, records the change in `tools/ue/model-pins.tsv` and refreshes
the docs that name a tier. Commit all of it together. Do not edit a `model:` or
`effort:` line by hand: `convert.sh --check` fails on one that `model-pins.tsv`
does not have, and `sync.sh` then refuses to run.

What this variant started with:

| What | Upstream | Here | Set in |
|---|---|---|---|
| Sonnet's effort | `medium`, Claude Code's default | `high` | `.claude/settings.json`: `modelSettings` → `claude-sonnet-5-5` → `effortLevel` |
| `creative-director`, `producer`, `technical-director` | Your session's level | `xhigh` | `model-pins.tsv` |
| `lead-programmer` | Sonnet | Opus | `model-pins.tsv` |
| `/brainstorm`, `/code-review`, `/create-architecture`, `/create-epics`, `/create-stories`, `/design-review`, `/design-system`, `/tech-debt`, `/vertical-slice` | Sonnet | Opus | `model-pins.tsv` |

`model-pins.tsv` has one row per skill or agent you have set; every other one
keeps upstream's lines. Delete a row, run `bash tools/ue/convert.sh`, and that file
goes back to upstream's value. Sonnet's effort is `UE_SONNET_MODEL_ID` and
`UE_SONNET_EFFORT` in `tools/ue/lib.sh`. The summary at the top of
`model-tiers.md` is generated and always current; the lists below it describe
upstream.

- Effort is set separately from the model. Claude Code's default is `medium` on
  Opus 5.5, Sonnet 5.5 and Haiku 5.5.
- Everything else on Opus, `lead-programmer` and the Opus skills included, uses
  the level you saved for Opus with `/effort`, or `medium` if you saved none.
  `CLAUDE_CODE_EFFORT_LEVEL` outranks all of these.
- A skill's `model:` applies until your next prompt, and a `sonnet` skill changes
  effort too. In a skill Claude starts, the conversation stays on Opus but
  reports Sonnet's level, `high`.
- `modelSettings` names one model version. When the `sonnet` alias moves to a
  new model, set `UE_SONNET_MODEL_ID` to its ID, run `bash tools/ue/convert.sh`
  and commit, or Sonnet falls back to that model's default effort.
- More work runs on Opus and Sonnet runs at a higher effort, so usage is higher.

## Syncing with upstream

The **Upstream sync** workflow runs daily and from the Actions tab's *Run
workflow* button. It fast-forwards `main` to upstream's `main`, and if
`unreal-engine` is behind, merges the release on a `sync/<version>` branch with
`tools/ue/sync.sh` and opens a pull request. It never merges.

- **One sync pull request at a time.** A newer release closes the older sync
  pull request the workflow opened as superseded; the new one contains both. A
  sync pull request you opened yourself is never closed: the new one names it.
- **An open `sync/*` pull request that already contains the release covers it**,
  whatever its branch is called, so a manual sync on `sync/manual` stops the
  workflow from syncing that release again.
- **A pull request you close without merging** turns that version down: the
  workflow skips it while its branch exists. Reopen the pull request, or delete
  the branch to get a fresh one.

For each pull request:

1. Read its summary and the release's section of `UPGRADING.md`.
2. Merge it with a merge commit.
3. Update your UE project with `tools/ue/install.sh`.

**When the workflow fails with files that need you**, do the sync locally. It
names each file and why (changed on both sides, or deleted on one side):

```bash
git fetch origin
git switch -c sync/manual origin/unreal-engine
bash tools/ue/sync.sh origin/main
# resolve the files it lists, git add (or git rm) them, then:
bash tools/ue/convert.sh --check
git commit
git push -u origin sync/manual
gh pr create --repo spirit986/Claude-Code-Game-Studios --base unreal-engine --fill
```

Open the pull request as soon as you push: until it is open, the daily run keeps
trying the release and failing.

- GitHub pauses a scheduled workflow after 60 days without repository activity.
  Upstream has gone longer than that between releases; re-enable the workflow in
  the Actions tab when it happens.
- If upstream ever adds a file under `.github/workflows/`, the workflow's token
  cannot push it to `main`. Update `main` yourself (`git fetch upstream`, then
  `git push origin upstream/main:main`), or give the workflow a fine-grained
  token with Workflows write access. Either push runs upstream's workflow here
  if it starts on a push: `main` keeps upstream's `.github/` unchanged, and
  `convert.sh` removes it only from `unreal-engine`. Cancel that run in the
  Actions tab, then open the workflow there and choose *… → Disable workflow*.
  A disabled workflow never runs in this repository, on any branch, so this is
  needed once per upstream workflow.
- In an installed project, the session-start notice for a new release points
  here: wait for (or merge) the sync pull request, then run the install. Never
  follow upstream's `UPGRADING.md` steps in the project; they bring Godot and
  Unity back.

## Installing into a UE project

```bash
bash tools/ue/install.sh --dry-run "/path/to/YourProject"
bash tools/ue/install.sh "/path/to/YourProject"
```

Point it at the folder that holds the `.uproject`. It installs the template's
committed `HEAD`, so check out `unreal-engine` and pull first.

| Files | What happens |
|---|---|
| The framework: `.claude/` (agents, skills, hooks, scripts, rules, docs, genres, engines, `settings.json`), `docs/`, the `CLAUDE.md` files | Added, or updated if you have not changed them. Files you changed are three-way merged with the template's new version; a clash is written with conflict markers and reported (exit 3). Files upstream deleted are removed unless you changed them. An installed file you deleted stays deleted (`--restore-deleted` brings them back) |
| `project.yaml`, `technical-preferences.md`, the three registries | Added once, then never replaced: your skills write them. When `project.yaml` has no engine, `engine.name: Unreal`, the version and the Unreal specialists are added to it |
| `.gitignore`, `.gitattributes` | Your files; a marked CCGS block is added and kept current. The LF rules in it keep the hooks working on Windows |
| `LICENSE` | Copied as `.claude/CCGS-LICENSE.txt`: the MIT licence asks for its notice in every copy |
| `update-agent.sh` | Added to the project's root and kept current. Run there, it changes that project only, and later installs merge with your change |
| `README.md`, `CHANGELOG.md`, `UPGRADING.md`, `.github/`, `tools/` | Not copied |
| `studio-tests/` | Only with `--with-studio-tests`, which later updates remember; `--without-studio-tests` stops it |
| Anything it did not install | Never touched: your own skills and agents, `settings.local.json`, agent memory |

- It records what it installed in `.claude/ccgs-install.txt`; commit that file
  with the rest.
- Line endings do not matter: files are compared and merged without CRs, so a
  project checked out by Git for Windows works the same.
- If a file cannot be written (read-only, or open in another program), it says
  which, records nothing and exits 4. Fix the cause and run it again.

**First install:**

1. Put the project under git (with Git LFS for `.uasset` and `.umap`), or back it
   up: without git there is no diff to review and no undo.
2. Close Claude Code in the project, then run the install.
3. Open Claude Code in the project from Windows, not WSL: under WSL the UE test
   runner builds Linux commands. Run `/setup-engine unreal 5.8` to finish the
   engine setup (language, editor path, commands).

**Blueprint-only projects** have no `Source/`, so `Source/CLAUDE.md` is skipped,
and CCGS's UE test tools expect a C++ module (`Source/<Module>/Private/Tests/`).
Adding any C++ class to the project creates one.

**After each sync:** pull `unreal-engine`, run the install again, and read the
release's section of `UPGRADING.md`. The install does not migrate
`project.yaml`, so new settings and one-off steps reach you only that way.

## Changing the UE version

Set `UE_VERSION` in `tools/ue/lib.sh`, run `bash tools/ue/convert.sh`, and open a
pull request. Then, in each project, run `/setup-engine upgrade` (or
`/setup-engine unreal <version>`). The reference docs in
`docs/engine-reference/unreal/` come from upstream; `/setup-engine refresh`
updates a project's copy, and the next install merges with it.
