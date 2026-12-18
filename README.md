# git-alias-kit

A curated git alias pack with an include-based config and a force-push wrapper. The guard uses `--force-with-lease` and refuses `main`, `master`, and `release/*`.

## Quick start

Clone the pack and point your global config at the alias file:

```sh
git clone https://github.com/refl1/git-alias-kit.git ~/.config/git-alias-pack
git config --global include.path ~/.config/git-alias-pack/aliases.gitconfig
git config --global alias.fp '!~/.config/git-alias-pack/bin/git-guard force-push'
```

For a repository-local setup, copy `.gitconfig` and `aliases.gitconfig` into the project and run:

```sh
git config --local include.path ../aliases.gitconfig
```

## Commands

| Alias | Runs | Purpose |
| --- | --- | --- |
| `git lg` | `log --graph --oneline --decorate` | compact history |
| `git st` | `status --short --branch` | short status |
| `git up` | `pull --rebase --autostash` | rebase on pull |
| `git amend` | `commit --amend --no-edit` | amend the last commit |
| `git unstage` | `restore --staged` | unstage paths |
| `git df` | `diff --stat` | summary of unstaged changes |
| `git fp` | `bin/git-guard force-push` | guarded force push |
| `git fpl` | `bin/git-guard force-push --dry-run` | print the guarded push |

## Guard options

`git fp` accepts an optional remote and ref. Defaults are `origin` and the current branch.

| Setting | Default | Effect |
| --- | --- | --- |
| `--dry-run` | off | print the push command without running it |
| `GIT_GUARD_DRY_RUN=1` | unset | same as `--dry-run` |
| remote | `origin` | first positional argument |
| ref | current branch | second positional argument |

Exit codes:

| Code | Meaning |
| --- | --- |
| `0` | push started, or dry run printed |
| `2` | usage error or unknown option |
| `3` | raw `--force` or `-f` rejected |
| `4` | protected branch rejected |
| `5` | detached HEAD and no ref supplied |

## Example

```sh
$ GIT_GUARD_DRY_RUN=1 git fp origin feature/login
git push --force-with-lease origin feature/login

$ git fp origin main
git-guard: refusing to force-push protected branch: main
```

## Development

```sh
bash -n bin/git-guard tests/test-aliases.sh
shellcheck -S error bin/git-guard tests/test-aliases.sh
bash tests/test-aliases.sh
python3 -m json.tool aliases.json >/dev/null
```

## Layout

- `.gitconfig` - defaults and the include entry
- `aliases.gitconfig` - alias definitions
- `aliases.json` - machine-readable alias catalog
- `bin/git-guard` - force-push guard
- `tests/test-aliases.sh` - config, catalog, and guard checks
