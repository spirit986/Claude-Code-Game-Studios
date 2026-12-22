<!-- The source of README.md: edit this file, never README.md. Then run
     bash tools/ue/convert.sh, which builds README.md from it, and commit both.
     Words in double braces are filled in by build_readme in convert.sh, and
     this note is left out of README.md. -->

# Claude Code Game Studios: UE-only variant

A game studio inside Claude Code, for Unreal Engine only: {{AGENTS}} specialist
agents and {{SKILLS}} skills that take a game from an idea through design,
architecture, sprints and release, with your approval at each step.

This is Claude Code Game Studios with the Godot and Unity parts removed,
`/setup-engine` set up for Unreal Engine {{UE_VERSION}}, and its own model and
effort tiers. Upstream releases are merged in automatically and arrive here as
pull requests. Everything that differs from upstream is listed in
[`.claude/docs/ue-variant.md`](.claude/docs/ue-variant.md).

## Use it in your Unreal project

```bash
git clone -b unreal-engine https://github.com/{{VARIANT_REPO}}.git ccgs-ue
bash ccgs-ue/tools/ue/install.sh --dry-run "/path/to/YourProject"
bash ccgs-ue/tools/ue/install.sh "/path/to/YourProject"
```

Point it at the folder that holds your `.uproject`, and put the project under git
first so you can review the install. Then open Claude Code in the project (from
Windows, not WSL) and run `/setup-engine unreal {{UE_VERSION}}`.

To update later: `git -C ccgs-ue pull`, then run the install again. It updates the
files you have not changed, merges the ones you have, and never touches your own
skills, agents or settings.

## Change an agent's or skill's model and effort

```bash
./update-agent.sh                                  # show every agent and skill
./update-agent.sh agents --update "producer,writer" --model opus --effort high
./update-agent.sh skills --update "code-review" --model sonnet
./update-agent.sh all --reset                      # everything on the session's model and effort
./update-agent.sh all --reset-effort-only          # keeps the models; --reset-model-only keeps the efforts
```

`./update-agent.sh --help` lists the rest. Run it here and commit the result, or run
it in your UE project to change that project only. How it fits with upstream
syncs: [`.claude/docs/ue-variant.md`](.claude/docs/ue-variant.md#model-and-effort).

{{UPSTREAM_CONFIGURATION}}

## How it stays current

The **Upstream sync** workflow runs daily. It keeps `main` an exact copy of
upstream, and when a new release lands it merges it into `unreal-engine` with
`tools/ue/sync.sh` and opens a pull request. Review that pull request, merge it
with a merge commit, then update your projects with the install.

## Documentation

| Read | For |
|---|---|
| [`.claude/docs/ue-variant.md`](.claude/docs/ue-variant.md) | This variant: branches, rules, syncing, installing, model tiers |
| [`docs/WORKFLOW-GUIDE.md`](docs/WORKFLOW-GUIDE.md) | Using the studio, from first session to release |
| [`.claude/docs/agent-roster.md`](.claude/docs/agent-roster.md) | The agents and what each one owns |
| [`.claude/docs/skills-reference.md`](.claude/docs/skills-reference.md) | Every slash command |
| [`UPGRADING.md`](UPGRADING.md) | What each upstream release changed, and its one-off steps |

## Credit

Credit goes to {{UPSTREAM_OWNER}}. This variant is built on
[Claude Code Game Studios]({{UPSTREAM_WEB}}), which does all the real work; this
repository only converts it for Unreal Engine and keeps it in step. If it helps
you, consider supporting the original project through
[GitHub Sponsors](https://github.com/sponsors/{{UPSTREAM_OWNER}}).

Released under the MIT licence; see [`LICENSE`](LICENSE).
